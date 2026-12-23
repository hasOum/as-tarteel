import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/journal.dart';
import '../models/models.dart';
import '../models/worship.dart';

/// What the app needs from storage. [Repo] is Firestore; tests and previews can use another.
abstract class DataRepo {
  Stream<Map<String, dynamic>?> userDoc();
  Stream<Map<String, PageState>> pages();
  Stream<Map<String, DayLog>> days();
  Future<void> savePlan(Plan plan);

  /// Saves only what moved forward, so it never overwrites a plan edited on another device.
  Future<void> saveCarried(List<CarryOver> carried);
  Future<void> saveReminders(List<Reminder> r);
  Future<void> saveReciter(String key, String id);
  Future<void> saveProfile(String? name, String? email);
  Future<void> savePages(Map<String, PageState> pages);
  Future<void> saveAudioReport(Map<String, dynamic> report);
  Future<void> saveDay(String key, DayLog d);
  Stream<Map<String, WorshipLog>> worshipDays();
  Future<void> saveWorship(WorshipSettings w);
  Future<void> saveWorshipDay(String key, WorshipLog d);
  Stream<Map<String, Bookmark>> bookmarks();

  /// Saves the bookmark [id], or removes it when [b] is null.
  Future<void> saveBookmark(String id, Bookmark? b);
  Stream<Map<String, Dua>> duas();

  /// Saves the dua [id], or removes it when [d] is null.
  Future<void> saveDua(String id, Dua? d);

  /// Small documents of their own: 'similar' (similar verses), 'ramadan-1448' (one Ramadan).
  Stream<Map<String, Map<String, dynamic>>> extras();

  /// Merges [part] into the document [id], so two devices never overwrite each other's days.
  Future<void> saveExtra(String id, Map<String, dynamic> part);

  /// Every daily log of the calendar year [year], for the yearly journey.
  Future<(Map<String, DayLog>, Map<String, WorshipLog>)> loadYear(int year);
  Future<void> deleteAll();
}

/// Reads and writes one user's data in Firestore.
///
/// How many days of logs are loaded.
const loggedDays = 90;

/// users/{uid}                 plan, reminders, reciter
/// users/{uid}/pages/{id}      colour, done, note (id: page for Hafs, w+page for Warsh, q+page for Qalun)
/// users/{uid}/days/{yyyy-mm-dd} 9-then-30 counts and review ticks
/// users/{uid}/audioReports/{id} audio problems the user reported (to read everyone's: Firebase console,
///                             Firestore, Query builder, collection group "audioReports")
/// users/{uid}/bookmarks/{id}  mushaf pages and verses bookmarked (id: riwayah-p+page or riwayah-surah-verse)
/// users/{uid}/duas/{id}       the private dua journal
/// users/{uid}/extras/{id}     similar verses known ("similar"), one document per Ramadan ("ramadan-1448")
/// users/{uid}/worship/{yyyy-mm-dd} worship items ticked that day (what to track: users/{uid}.worship)
class Repo implements DataRepo {
  Repo(this.uid);
  final String uid;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> get _user => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _pages => _user.collection('pages');
  CollectionReference<Map<String, dynamic>> get _days => _user.collection('days');
  CollectionReference<Map<String, dynamic>> get _reports => _user.collection('audioReports');
  CollectionReference<Map<String, dynamic>> get _worship => _user.collection('worship');
  CollectionReference<Map<String, dynamic>> get _extras => _user.collection('extras');

  CollectionReference<Map<String, dynamic>> get _bookmarks => _user.collection('bookmarks');
  CollectionReference<Map<String, dynamic>> get _duas => _user.collection('duas');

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
  Future<void> saveCarried(List<CarryOver> carried) => _user.set({
        'plan': {'carried': [for (final c in carried) c.toMap()]},
      }, SetOptions(merge: true));
  @override
  Future<void> saveReminders(List<Reminder> r) =>
      _user.set({'reminders': r.map((e) => e.toMap()).toList()}, SetOptions(merge: true));
  @override
  Future<void> saveReciter(String key, String id) => _user.set({key: id}, SetOptions(merge: true));
  @override
  Future<void> saveProfile(String? name, String? email) =>
      _user.set({'name': name, 'email': email, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  @override
  Future<void> savePages(Map<String, PageState> pages) async {
    final all = pages.entries.toList();
    final commits = <Future<void>>[];
    for (var i = 0; i < all.length; i += 400) {
      final batch = _db.batch();
      for (final e in all.skip(i).take(400)) {
        batch.set(_pages.doc(e.key), e.value.toMap());
      }
      commits.add(batch.commit()); // not awaited one by one: offline, a commit waits for the server
    }
    await Future.wait(commits);
  }

  @override
  Future<void> saveAudioReport(Map<String, dynamic> report) => _reports.add({...report, 'sentAt': FieldValue.serverTimestamp()});
  @override
  Future<void> saveDay(String key, DayLog d) => _days.doc(key).set(d.toMap());

  @override
  Stream<Map<String, Bookmark>> bookmarks() =>
      _bookmarks.snapshots().map((q) => {for (final d in q.docs) d.id: Bookmark.fromMap(d.data())});
  @override
  Future<void> saveBookmark(String id, Bookmark? b) =>
      b == null ? _bookmarks.doc(id).delete() : _bookmarks.doc(id).set(b.toMap());
  @override
  Stream<Map<String, Dua>> duas() => _duas.snapshots().map((q) => {for (final d in q.docs) d.id: Dua.fromMap(d.id, d.data())});
  @override
  Future<void> saveDua(String id, Dua? d) => d == null ? _duas.doc(id).delete() : _duas.doc(id).set(d.toMap());

  @override
  Stream<Map<String, Map<String, dynamic>>> extras() => _extras.snapshots().map((q) => {for (final d in q.docs) d.id: d.data()});
  @override
  Future<void> saveExtra(String id, Map<String, dynamic> part) => _extras.doc(id).set(part, SetOptions(merge: true));

  @override
  Future<(Map<String, DayLog>, Map<String, WorshipLog>)> loadYear(int year) async {
    Future<QuerySnapshot<Map<String, dynamic>>> read(CollectionReference<Map<String, dynamic>> c) => c
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: '$year-01-01', isLessThanOrEqualTo: '$year-12-31')
        .get();
    final (d, w) = await (read(_days), read(_worship)).wait;
    return ({for (final x in d.docs) x.id: DayLog.fromMap(x.data())}, {for (final x in w.docs) x.id: WorshipLog.fromMap(x.data())});
  }

  /// Deletes every document of this user (used before deleting the account).
  @override
  Future<void> deleteAll() async {
    for (final col in [_pages, _days, _worship, _reports, _bookmarks, _duas, _extras]) {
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
