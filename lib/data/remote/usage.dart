import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/cloud.dart';

/// Counts what each day really costs, against the plan of 50 reads and 16
/// writes for a person.
class CountingCloud implements Cloud {
  const CountingCloud(this._cloud, this._db, this._clock);

  static const _key = 'usage';
  static const _days = 7;

  final Cloud _cloud;
  final AppDatabase _db;
  final Clock _clock;

  Future<void> _count({int reads = 0, int writes = 0}) =>
      _db.transaction(() async {
        final all = await readUsage(_db);
        final day = _clock.nowUtc().toIso8601String().substring(0, 10);
        final now = all[day] ?? (reads: 0, writes: 0);
        all[day] = (reads: now.reads + reads, writes: now.writes + writes);
        final kept = (all.keys.toList()..sort()).reversed.take(_days);
        await writeKey(
          _db,
          _key,
          jsonEncode({
            for (final day in kept) day: [all[day]!.reads, all[day]!.writes],
          }),
        );
      });

  /// The rules read the space once more, except for one's own.
  static int _rule(String path) =>
      path.startsWith('spaces/p_') || !path.startsWith('spaces/') ? 0 : 1;

  @override
  Future<CloudDoc?> read(String path) async {
    await _count(reads: 1 + (path.split('/').length > 2 ? _rule(path) : 0));
    return await _cloud.read(path);
  }

  @override
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after}) async {
    final found = await _cloud.spacesOf(uid, after: after);
    await _count(reads: found.isEmpty ? 1 : found.length);
    return found;
  }

  @override
  Future<List<String>> invitesOf(String uid) async {
    final found = await _cloud.invitesOf(uid);
    await _count(reads: found.isEmpty ? 1 : found.length);
    return found;
  }

  @override
  Future<List<CloudDoc>> changed(String collection, {DateTime? after}) async {
    final found = await _cloud.changed(collection, after: after);
    await _count(reads: (found.isEmpty ? 1 : found.length) + _rule(collection));
    return found;
  }

  @override
  Future<void> write(List<CloudWrite> writes) async {
    await _cloud.write(writes);
    await _count(
      writes: writes.length,
      reads: {
        for (final write in writes)
          if (write.path.split('/').length > 2 && _rule(write.path) > 0)
            write.path.split('/')[1],
      }.length,
    );
  }

  @override
  Stream<CloudDoc?> watch(String path) =>
      _cloud.watch(path).asyncMap((doc) async {
        await _count(reads: 1);
        return doc;
      });
}

/// The last days, by date in UTC.
Future<Map<String, ({int reads, int writes})>> readUsage(AppDatabase db) async {
  final saved = await readKey(db, CountingCloud._key);
  if (saved == null) return {};
  return {
    for (final MapEntry(:key, :value)
        in (jsonDecode(saved) as Map<String, Object?>).entries)
      if (value case [final int reads, final int writes])
        key: (reads: reads, writes: writes),
  };
}
