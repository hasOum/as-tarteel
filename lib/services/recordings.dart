import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import '../data/quran.dart';

/// One recitation recorded by the user, of verses [from] to [to] (ids in the riwayah's text).
class Recording {
  const Recording(this.path, this.riwayah, this.page, this.from, this.to, this.at);
  final String path; // a file, or a blob address on the web
  final Riwayah riwayah;
  final int page;
  final int from;
  final int to;
  final DateTime at;

  /// The file name holds everything about the recording: hafs_50_293_294_1766456400000.m4a
  static String fileName(Riwayah r, int page, int from, int to, DateTime at) =>
      '${riwayahCode(r)}_${page}_${from}_${to}_${at.millisecondsSinceEpoch}.m4a';

  static Recording? parse(String path) {
    final m = RegExp(r'(hafs|warsh|qalun)_(\d+)_(\d+)_(\d+)_(\d+)\.m4a$').firstMatch(path);
    if (m == null) return null;
    int n(int i) => int.parse(m[i]!);
    return Recording(path, riwayahFromCode(m[1]), n(2), n(3), n(4), DateTime.fromMillisecondsSinceEpoch(n(5)));
  }
}

/// The user's recordings, kept on the device only: never uploaded. On the web they last as long as the page.
class Recordings {
  static final List<Recording> _web = [];

  static Future<Directory> _folder() async {
    final d = Directory('${(await getApplicationDocumentsDirectory()).path}/recordings');
    return d.create(recursive: true);
  }

  /// Where to write a new recording ('' on the web, where the browser keeps it).
  static Future<String> newPath(Riwayah r, int page, int from, int to, DateTime at) async =>
      kIsWeb ? '' : '${(await _folder()).path}/${Recording.fileName(r, page, from, to, at)}';

  static void add(Recording r) {
    if (kIsWeb) _web.add(r);
  }

  /// The recordings of a page, latest first.
  static Future<List<Recording>> ofPage(Riwayah r, int page) async {
    final all = kIsWeb
        ? _web
        : [
            await for (final f in (await _folder()).list())
              if (f is File) ?Recording.parse(f.path),
          ];
    return [for (final x in all) if (x.riwayah == r && x.page == page) x]..sort((a, b) => b.at.compareTo(a.at));
  }

  static Future<void> delete(Recording r) async {
    if (kIsWeb) {
      _web.remove(r);
    } else {
      await File(r.path).delete();
    }
  }

  static Future<void> deleteAll() async {
    _web.clear();
    if (kIsWeb) return;
    await (await _folder()).delete(recursive: true);
  }
}
