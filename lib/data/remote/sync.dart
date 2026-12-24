import 'dart:async';
import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/own_space.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/doc_codec.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/day.dart';
import 'package:drift/drift.dart';

/// What a run of sync came to.
enum SyncOutcome { done, offline, signedOut, off }

/// Sends what waits in the outbox and brings in what changed elsewhere.
///
/// Every entry has its own ID, so sending or reading one twice changes
/// nothing. It may run in the app and in the background at the same time.
class Sync {
  Sync(this._db, {required this._cloud, required this._clock});

  /// The cloud's clock may be a little apart between two saves.
  static const _overlap = Duration(seconds: 10);
  static const List<int> _retryMinutes = [1, 5, 15, 60];
  static const _together = 100;

  final AppDatabase _db;
  final Cloud _cloud;
  final Clock _clock;
  Future<void> _last = Future.value();

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  /// Sends, and with [pull] also reads. [force] tries again at once what had
  /// to wait. A second call waits until the first one is done.
  Future<SyncOutcome> run({bool pull = true, bool force = false}) {
    final work = _last.then((_) => _run(pull: pull, force: force));
    _last = work.then((_) {}, onError: (_) {});
    return work;
  }

  Future<SyncOutcome> _run({required bool pull, required bool force}) async {
    final account = await AccountStore(_db).read();
    if (account == null || !account.isSyncOn) return SyncOutcome.off;
    try {
      if (await _cursor(_ready(account.uid)) == null) await _begin(account.uid);
      await _push(account, force: force);
      if (pull) {
        await _pull(account.uid);
        await writeKey(
          _db,
          AccountStore.syncedKey,
          '${_clock.nowUtc().millisecondsSinceEpoch}',
        );
      }
      await _setSignedOut(false);
      return SyncOutcome.done;
    } on CloudException catch (error) {
      if (error.problem != CloudProblem.signedOut) return SyncOutcome.offline;
      await _setSignedOut(true);
      return SyncOutcome.signedOut;
    }
  }

  Future<void> _setSignedOut(bool value) async {
    final now = await readKey(_db, AccountStore.signedOutKey) != null;
    if (now != value) {
      await writeKey(_db, AccountStore.signedOutKey, value ? '1' : null);
    }
  }

  /// Does [work] while no sync runs, such as deleting the account.
  Future<T> alone<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Deletes everything of the person from the cloud.
  Future<void> deleteAll(String uid) async {
    final own = 'spaces/p_$uid';
    // Parts first: without the space nobody could reach them any more.
    for (final part in const ['days', 'routines', 'updates']) {
      final docs = await _cloud.changed('$own/$part');
      for (var i = 0; i < docs.length; i += _together) {
        await _cloud.write([
          for (final doc in docs.skip(i).take(_together)) DeleteDoc(doc.path),
        ]);
      }
    }
    await _cloud.write([DeleteDoc('users/$uid')]);
    if (await _cloud.read(own) != null) await _cloud.write([DeleteDoc(own)]);
  }

  // ---- Where each part stands ----

  static String _ready(String uid) => 'ready/$uid';

  Future<Map<String, Object?>> _cursors() async =>
      switch (await readKey(_db, AccountStore.cursorsKey)) {
        null => {},
        final saved => jsonDecode(saved) as Map<String, Object?>,
      };

  Future<DateTime?> _cursor(String name) async =>
      switch ((await _cursors())[name]) {
        final int at => DateTime.fromMicrosecondsSinceEpoch(at, isUtc: true),
        _ => null,
      };

  Future<void> _setCursor(String name, DateTime at) =>
      _db.transaction(() async {
        final cursors = await _cursors();
        final now = cursors[name];
        if (now is int && now >= at.microsecondsSinceEpoch) return;
        cursors[name] = at.microsecondsSinceEpoch;
        await writeKey(_db, AccountStore.cursorsKey, jsonEncode(cursors));
      });

  static DateTime? _after(DateTime? cursor) => cursor?.subtract(_overlap);

  static DateTime? _latest(List<CloudDoc> docs) => docs.isEmpty
      ? null
      : docs.map((d) => d.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);

  /// Makes the person's own space in the cloud, once for each account.
  Future<void> _begin(String uid) async {
    final own = 'spaces/p_$uid';
    if (await _cloud.read(own) == null) {
      await _cloud.write([
        PutDoc(own, {
          'type': 'personal',
          'ownerUid': uid,
          'doerUid': uid,
          'members': {uid: 'doer'},
          'memberIds': [uid],
          'updatedAt': const ServerTime(),
        }),
      ]);
    }
    // What the account already has comes first, so that a new phone does not
    // replace the settings in it. Then this phone tells of itself.
    await _pull(uid);
    await enqueueSettings(_db);
    await _setCursor(_ready(uid), _clock.nowUtc());
  }

  // ---- Sending ----

  Future<void> _push(Account account, {required bool force}) async {
    final rows =
        await (_db.select(_db.outbox)
              ..where(
                (o) => force
                    ? const Constant(true)
                    : o.nextTryAt.isSmallerOrEqualValue(_now),
              )
              ..orderBy([(o) => OrderingTerm(expression: o.seq)]))
            .get();
    if (rows.isEmpty) return;
    final parcel = _Parcel(_db, account);
    for (final row in rows) {
      await parcel.add(row);
    }
    // What the days name must be there first.
    final (first, days) = await parcel.pack();
    for (var i = 0; i < first.length; i += _together) {
      final part = first.skip(i).take(_together).toList();
      if (!await _send(part) && part.length > 1) {
        // One of them is wrong, and the others should not wait for it.
        for (final item in part) {
          await _send([item]);
        }
      }
    }
    for (var i = 0; i < days.length; i += 10) {
      await Future.wait([
        for (final item in days.skip(i).take(10)) _send([item]),
      ]);
    }
  }

  /// False when the cloud refused it.
  Future<bool> _send(List<_Item> items) async {
    final rows = [for (final item in items) ...item.rows];
    final writes = [for (final item in items) ...item.writes];
    // Several changes of one space tell of themselves once.
    final spaces = {for (final item in items) ...item.touches};
    try {
      if (writes.isNotEmpty) {
        await _cloud.write([
          ...writes,
          for (final space in spaces)
            if (!writes.any((w) => w.path == space))
              PutDoc(space, const {'updatedAt': ServerTime()}, merge: true),
        ]);
      }
    } on CloudException catch (error) {
      switch (error.problem) {
        case CloudProblem.signedOut:
          rethrow;
        case CloudProblem.offline:
          await _db.transaction(() async {
            for (final row in rows) {
              final wait = _retryMinutes[row.attempts.clamp(0, 3)];
              await _later(row, _now + wait * 60, 'offline');
            }
          });
          rethrow;
        case CloudProblem.refused:
          if (items.length > 1) return false;
          // It stays, and the person is told. Nothing is dropped silently.
          await _db.transaction(() async {
            for (final row in rows) {
              await _later(row, _now + 24 * 60 * 60, 'refused');
            }
          });
          return false;
      }
    }
    await (_db.delete(
      _db.outbox,
    )..where((o) => o.seq.isIn([for (final row in rows) row.seq]))).go();
    return true;
  }

  Future<void> _later(OutboxRow row, int at, String error) =>
      (_db.update(_db.outbox)..where((o) => o.seq.equals(row.seq))).write(
        OutboxCompanion(
          attempts: Value(row.attempts + 1),
          nextTryAt: Value(at),
          lastError: Value(error),
        ),
      );

  // ---- Reading ----

  Future<void> _pull(String uid) async {
    final spaces = await _cloud.spacesOf(
      uid,
      after: _after(await _cursor('spaces')),
    );
    for (final space in spaces) {
      // The overlap brings the same one again.
      if (await _cursor(space.path) == space.updatedAt) continue;
      await _pullSpace(uid, space);
      await _setCursor(space.path, space.updatedAt);
    }
    if (_latest(spaces) case final latest?) await _setCursor('spaces', latest);
    await _pullDays(uid, personalSpace);
  }

  Future<void> _pullSpace(String uid, CloudDoc space) async {
    if (space.path != 'spaces/p_$uid') return;
    await _db.transaction(() => ownSpace(_db));
    await _pullRoutines(uid, personalSpace);
    final own = await _cloud.read('users/$uid');
    if (own != null) await _applyOwn(own.data);
  }

  static String cloudId(String uid, String space) =>
      space == personalSpace ? 'p_$uid' : space;

  Future<void> _pullRoutines(String uid, String space) async {
    final name = 'spaces/${cloudId(uid, space)}/routines';
    final docs = await _cloud.changed(name, after: _after(await _cursor(name)));
    for (final doc in docs) {
      await _applyRoutine(space, doc);
    }
    if (_latest(docs) case final latest?) await _setCursor(name, latest);
  }

  Future<void> _applyRoutine(String space, CloudDoc doc) =>
      _db.transaction(() async {
        final id = doc.path.split('/').last;
        // This phone's own change is newer and goes out next.
        if (await isWaiting(_db, 'spaces/$space/routines/$id')) return;
        final read = routineFromCloud(
          id,
          doc.data,
          spaceId: space,
          updatedAt: doc.updatedAt.millisecondsSinceEpoch ~/ 1000,
        );
        if (read == null) return;
        final known = await (_db.select(
          _db.routines,
        )..where((r) => r.id.equals(id))).getSingleOrNull();
        // An ID of another space is not theirs to change.
        if (known != null && known.spaceId != space) return;
        await _db
            .into(_db.routines)
            .insert(read.routine, onConflict: DoUpdate((_) => read.routine));
        await (_db.delete(
          _db.routineVersions,
        )..where((v) => v.routineId.equals(id))).go();
        for (final version in read.versions) {
          await _db.into(_db.routineVersions).insert(version);
        }
      });

  Future<void> _pullDays(String uid, String space) async {
    final name = 'spaces/${cloudId(uid, space)}/days';
    final docs = await _cloud.changed(name, after: _after(await _cursor(name)));
    for (final doc in docs) {
      await _applyDay(uid, space, doc);
    }
    if (_latest(docs) case final latest?) await _setCursor(name, latest);
  }

  Future<void> _applyDay(String uid, String space, CloudDoc doc) async {
    final day = Day.tryParse(doc.path.split('/').last);
    if (day == null) return;
    final entries = doc.data['e'];
    final events = <EventsCompanion>[
      if (entries is Map<String, Object?>)
        for (final MapEntry(key: id, value: entry) in entries.entries)
          ?eventFromCloud(id, entry, spaceId: space, day: day),
    ];
    // A routine made a moment ago may not have come with the others.
    for (final id in {for (final event in events) event.routineId.value}) {
      if (await _knows(space, id)) continue;
      final routine = await _cloud.read(
        'spaces/${cloudId(uid, space)}/routines/$id',
      );
      if (routine != null) await _applyRoutine(space, routine);
    }
    await _db.transaction(() async {
      for (final event in events) {
        if (!await _knows(space, event.routineId.value)) continue;
        await _db
            .into(_db.events)
            .insert(event, mode: InsertMode.insertOrIgnore);
      }
      if (space == personalSpace) await _applyNote(day, doc.data['n']);
    });
  }

  Future<bool> _knows(String space, String routine) async =>
      await (_db.select(_db.routines)
            ..where((r) => r.id.equals(routine) & r.spaceId.equals(space)))
          .getSingleOrNull() !=
      null;

  Future<void> _applyNote(Day day, Object? note) async {
    if (note is! Map<String, Object?>) return;
    if (await isWaiting(_db, 'private/notes/$day')) return;
    final (mood, words, reasons, closed) = (
      note['m'],
      note['t'],
      note['r'],
      note['c'],
    );
    final row = DayNotesCompanion(
      day: Value('$day'),
      mood: Value(mood is int && mood >= 1 && mood <= 5 ? mood : null),
      note: Value(
        words is String && words.isNotEmpty && words.length <= 140
            ? words
            : null,
      ),
      reasons: Value(reasons is String ? reasons : '{}'),
      closedAt: Value(closed is int ? closed : null),
    );
    await _db.into(_db.dayNotes).insert(row, onConflict: DoUpdate((_) => row));
  }

  /// Goals, reminders, pauses and settings of the person. A value of null was
  /// deleted on another phone.
  Future<void> _applyOwn(Map<String, Object?> own) async {
    Iterable<MapEntry<String, Object?>> of(String name) => switch (own[name]) {
      final Map<String, Object?> map => map.entries,
      _ => const [],
    };
    await _db.transaction(() async {
      for (final MapEntry(key: id, :value) in of('goals')) {
        if (await isWaiting(_db, 'private/goals/$id')) continue;
        await (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
        if (value
            case {
              'r': final String routine,
              'n': final num amount,
              'f': final String from,
              't': final String to,
            }
            when await _exists(routine)) {
          await _db
              .into(_db.goals)
              .insert(
                GoalsCompanion.insert(
                  id: id,
                  routineId: routine,
                  amount: amount.toDouble(),
                  fromDay: from,
                  toDay: to,
                ),
              );
        }
      }
      for (final MapEntry(key: id, :value) in of('reminders')) {
        if (await isWaiting(_db, 'private/reminders/$id')) continue;
        if (!await _exists(id)) continue;
        await (_db.delete(
          _db.reminders,
        )..where((r) => r.routineId.equals(id))).go();
        if (value is! List<Object?>) continue;
        for (final reminder in value) {
          if (reminder case {'s': final int slot, 'o': final int offset}) {
            await _db
                .into(_db.reminders)
                .insertOnConflictUpdate(
                  RemindersCompanion.insert(
                    routineId: id,
                    slot: slot,
                    offsetMin: Value(offset),
                    important: Value(reminder['i'] == true ? 1 : 0),
                    everyMin: Value(
                      reminder['e'] is int ? reminder['e']! as int : null,
                    ),
                  ),
                );
          }
        }
      }
      for (final MapEntry(key: id, :value) in of('pauses')) {
        await _applyPause(id, value);
      }
      if (!await isWaiting(_db, 'private/makeup')) {
        for (final MapEntry(key: prayer, :value) in of('makeup')) {
          if (value case {'n': final int count, 'f': final String day}) {
            await _db
                .into(_db.makeupOpening)
                .insertOnConflictUpdate(
                  MakeupOpeningCompanion.insert(
                    prayer: prayer,
                    count: count,
                    asOf: day,
                  ),
                );
          }
        }
      }
      for (final MapEntry(:key, :value) in of('settings')) {
        if (value is! String || !_shared.contains(key)) continue;
        if (await isWaiting(_db, 'private/settings/$key')) continue;
        // How the app looks is chosen on each phone. It only comes along to a
        // new one.
        if (key == 'settings' && await _isStarted()) continue;
        await writeKey(_db, key, value);
      }
      if (own['name'] case final String name
          when !await isWaiting(_db, 'private/name')) {
        await AccountStore(_db).change((now) => now.copyWith(name: name));
      }
    });
  }

  static const Set<String> _shared = {'settings', 'prayer'};

  Future<bool> _isStarted() async => switch (await readKey(_db, 'settings')) {
    null => false,
    final value =>
      (jsonDecode(value) as Map<String, Object?>)['started'] == true,
  };

  Future<bool> _exists(String routine) async =>
      await (_db.select(
        _db.routines,
      )..where((r) => r.id.equals(routine))).getSingleOrNull() !=
      null;

  Future<void> _applyPause(String id, Object? value) async {
    if (value case {'s': final String space}
        when await isWaiting(_db, 'spaces/$space/pauses/$id')) {
      return;
    }
    await (_db.delete(_db.pauses)..where((p) => p.id.equals(id))).go();
    if (value case {'s': final String space, 'f': final String from}) {
      final known = await (_db.select(
        _db.spaces,
      )..where((s) => s.id.equals(space))).getSingleOrNull();
      final routine = value['r'] as String?;
      if (known == null || (routine != null && !await _exists(routine))) return;
      await _db
          .into(_db.pauses)
          .insert(
            PausesCompanion.insert(
              id: id,
              spaceId: space,
              fromDay: from,
              toDay: Value(value['t'] as String?),
              reason: Value(value['w'] as String?),
              routineId: Value(routine),
              onlyPrayers: Value(value['p'] == true ? 1 : 0),
            ),
          );
    }
  }
}

/// Something that goes out together, and the rows it settles.
class _Item {
  _Item(this.rows, this.writes, {this.touches = const {}});

  final List<OutboxRow> rows;
  final List<CloudWrite> writes;

  /// Spaces whose other phones should look for the change.
  final Set<String> touches;
}

/// Joins what waits into as few writes as possible.
class _Parcel {
  _Parcel(this._db, this._account);

  final AppDatabase _db;
  final Account _account;
  final Map<String, List<OutboxRow>> _byPath = {};

  String get _uid => _account.uid;

  Future<void> add(OutboxRow row) async =>
      _byPath.putIfAbsent(row.path, () => []).add(row);

  /// First what days depend on, then the days.
  Future<(List<_Item>, List<_Item>)> pack() async {
    final first = <_Item>[];
    final days = <(String, Day), _Item>{};
    final own = <String, Object?>{};
    final ownRows = <OutboxRow>[];
    void mine(List<OutboxRow> rows, String part, Map<String, Object?> values) {
      ownRows.addAll(rows);
      (own.putIfAbsent(part, () => <String, Object?>{})!
              as Map<String, Object?>)
          .addAll(values);
    }

    for (final MapEntry(key: path, value: rows) in _byPath.entries) {
      switch (path.split('/')) {
        case ['spaces', final space, 'routines', final id]:
          first.add(await _routine(space, id, rows));
        case ['spaces', final space, 'days', final day]:
          final item = days.putIfAbsent((
            space,
            Day.parse(day),
          ), () => _Item([], []));
          item.rows.addAll(rows);
        case ['private', 'notes', final day]:
          days
              .putIfAbsent((personalSpace, Day.parse(day)), () => _Item([], []))
              .rows
              .addAll(rows);
        case ['spaces', final space, 'pauses', final id]:
          mine(rows, 'pauses', {id: await _pause(space, id)});
        case ['private', 'goals', final id]:
          mine(rows, 'goals', {id: await _goal(id)});
        case ['private', 'reminders', final id]:
          mine(rows, 'reminders', {id: await _reminders(id)});
        case ['private', 'makeup']:
          mine(rows, 'makeup', {
            for (final row in await _db.select(_db.makeupOpening).get())
              row.prayer: {'n': row.count, 'f': row.asOf},
          });
        case ['private', 'settings', final key]:
          mine(rows, 'settings', {key: await readKey(_db, key)});
        case ['private', 'name']:
          ownRows.addAll(rows);
          own['name'] = _account.name;
      }
    }
    if (ownRows.isNotEmpty) {
      first.add(
        _Item(
          ownRows,
          [
            PutDoc('users/$_uid', {
              ...own,
              'updatedAt': const ServerTime(),
            }, merge: true),
          ],
          touches: {'spaces/p_$_uid'},
        ),
      );
    }
    for (final MapEntry(key: (space, day), value: item) in days.entries) {
      if (await _day(space, day, item.rows) case final write?) {
        item.writes.add(write);
      }
    }
    return (first, days.values.toList());
  }

  Future<_Item> _routine(String space, String id, List<OutboxRow> rows) async {
    final row = await (_db.select(
      _db.routines,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (row == null) return _Item(rows, []);
    final versions =
        await (_db.select(_db.routineVersions)
              ..where((v) => v.routineId.equals(id))
              ..orderBy([(v) => OrderingTerm(expression: v.fromDay)]))
            .get();
    final cloud = 'spaces/${Sync.cloudId(_uid, space)}';
    return _Item(
      rows,
      [
        PutDoc('$cloud/routines/$id', {
          ...routineToCloud(row, versions, uid: _uid),
          'updatedAt': const ServerTime(),
        }),
      ],
      touches: {cloud},
    );
  }

  Future<PutDoc?> _day(String space, Day day, List<OutboxRow> rows) async {
    final ids = <String>{};
    var isAll = false;
    var hasNote = false;
    for (final row in rows) {
      hasNote |= row.path.startsWith('private/');
      final payload = jsonDecode(row.payload) as Map<String, Object?>;
      if (payload['event'] case final String id) ids.add(id);
      isAll |= payload['all'] == true;
    }
    final events =
        await (_db.select(_db.events)..where(
              (e) =>
                  e.spaceId.equals(space) &
                  e.day.equals('$day') &
                  (isAll ? const Constant(true) : e.id.isIn(ids)),
            ))
            .get();
    if (events.isEmpty && !hasNote) return null;
    return PutDoc('spaces/${Sync.cloudId(_uid, space)}/days/$day', {
      if (events.isNotEmpty) ...{
        'e': {
          for (final event in events)
            event.id: eventToCloud(
              event,
              uid: _uid,
              shared: space != personalSpace,
            ),
        },
        'tz': events.last.zone,
      },
      if (hasNote) 'n': await _note(day),
      'updatedAt': const ServerTime(),
    }, merge: true);
  }

  Future<Map<String, Object?>> _note(Day day) async {
    final row = await (_db.select(
      _db.dayNotes,
    )..where((n) => n.day.equals('$day'))).getSingleOrNull();
    final reasons = row == null
        ? const <String, Object?>{}
        : jsonDecode(row.reasons) as Map<String, Object?>;
    return {
      'm': row?.mood ?? const NoValue(),
      't': row?.note ?? const NoValue(),
      'c': row?.closedAt ?? const NoValue(),
      // Merging keeps what is not named, so all of them are one value.
      'r': jsonEncode(reasons),
    };
  }

  Future<Object?> _pause(String space, String id) async {
    final row = await (_db.select(
      _db.pauses,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : {
            's': space,
            'f': row.fromDay,
            't': row.toDay,
            'w': row.reason,
            'r': row.routineId,
            'p': row.onlyPrayers == 1,
          };
  }

  Future<Object?> _goal(String id) async {
    final row = await (_db.select(
      _db.goals,
    )..where((g) => g.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : {
            'r': row.routineId,
            'n': row.amount,
            'f': row.fromDay,
            't': row.toDay,
          };
  }

  Future<Object?> _reminders(String id) async => [
    for (final row in await (_db.select(
      _db.reminders,
    )..where((r) => r.routineId.equals(id))).get())
      {
        's': row.slot,
        'o': row.offsetMin,
        'i': row.important == 1,
        'e': row.everyMin,
      },
  ];
}
