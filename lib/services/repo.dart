import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import '../models/worship.dart';

/// What the app needs from storage. [Repo] is Firestore; tests and previews can use another.
abstract class DataRepo {
  Stream<Map<String, dynamic>?> userDoc();
  Stream<Map<String, PageState>> pages();
  Stream<Map<String, DayLog>> days();
  Future<void> savePlan(Plan plan);
  Future<void> saveReminders(List<Reminder> r);
  Future<void> saveReciter(String key, String id);
  Future<void> saveProfile(String? name, String? email);
  Future<void> savePage(String id, PageState s);
  Future<void> saveDay(String key, DayLog d);
  Stream<Map<String, WorshipLog>> worshipDays();
  Future<void> saveWorship(WorshipSettings w);
  Future<void> saveWorshipDay(String key, WorshipLog d);
  Future<void> deleteAll();
}

/// Reads and writes one user's data in Firestore.
///
/// How many days of logs are loaded.
const loggedDays = 90;

/// users/{uid}                 plan, reminders, reciter
/// users/{uid}/pages/{id}      colour, done, note (id: page for Hafs, w+page for Warsh, q+page for Qalun)
/// users/{uid}/days/{yyyy-mm-dd} 9-then-30 counts and review ticks
/// users/{uid}/worship/{yyyy-mm-dd} worship items ticked that day (what to track: users/{uid}.worship)
class Repo implements DataRepo {
  Repo(this.uid);
  final String uid;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> get _user => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _pages => _user.collection('pages');
  CollectionReference<Map<String, dynamic>> get _days => _user.collection('days');
  CollectionReference<Map<String, dynamic>> get _worship => _user.collection('worship');

  @override
  Stream<Map<String, dynamic>?> userDoc() => _user.snapshots().map((s) => s.data());

  @override
  Stream<Map<String, PageState>> pages() => _pages.snapshots().map((q) => {
        for (final d in q.docs) d.id: PageState.fromMap(d.data()),
      });

  /// The last 90 days of logs (enough for the streak and the week strip).
  @override
  Stream<Map<String, DayLog>> days() {
    final from = dateKey(DateTime.now().subtract(const Duration(days: loggedDays)));
    return _days
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: from)
        .snapshots()
        .map((q) => {for (final d in q.docs) d.id: DayLog.fromMap(d.data())});
  }

  /// The last 90 days of worship ticks.
  @override
  Stream<Map<String, WorshipLog>> worshipDays() {
    final from = dateKey(DateTime.now().subtract(const Duration(days: loggedDays)));
    return _worship
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: from)
        .snapshots()
        .map((q) => {for (final d in q.docs) d.id: WorshipLog.fromMap(d.data())});
  }

  @override
  Future<void> saveWorship(WorshipSettings w) => _user.set({'worship': w.toMap()}, SetOptions(merge: true));
  @override
  Future<void> saveWorshipDay(String key, WorshipLog d) => _worship.doc(key).set(d.toMap());

  @override
  Future<void> savePlan(Plan plan) => _user.set({'plan': plan.toMap()}, SetOptions(merge: true));
  @override
  Future<void> saveReminders(List<Reminder> r) =>
      _user.set({'reminders': r.map((e) => e.toMap()).toList()}, SetOptions(merge: true));
  @override
  Future<void> saveReciter(String key, String id) => _user.set({key: id}, SetOptions(merge: true));
  @override
  Future<void> saveProfile(String? name, String? email) =>
      _user.set({'name': name, 'email': email, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  @override
  Future<void> savePage(String id, PageState s) => _pages.doc(id).set(s.toMap());
  @override
  Future<void> saveDay(String key, DayLog d) => _days.doc(key).set(d.toMap());

  /// Deletes every document of this user (used before deleting the account).
  @override
  Future<void> deleteAll() async {
    for (final col in [_pages, _days, _worship]) {
      final q = await col.get();
      for (var i = 0; i < q.docs.length; i += 400) {
        final batch = _db.batch();
        for (final d in q.docs.skip(i).take(400)) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    }
    await _user.delete();
  }
}
