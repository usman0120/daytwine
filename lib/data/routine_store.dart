import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_reasons.dart';
import 'package:daytwine/data/own_space.dart';
import 'package:daytwine/data/reminder_store.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:drift/drift.dart';

/// A saved routine, ready to be edited.
typedef EditableRoutine = ({
  RoutineDraft draft,

  /// It has begun, so changes start today and the start date is fixed.
  bool hasStarted,

  /// Past days or logs depend on how it is tracked, so that stays (R9).
  bool keepsKind,
});

/// Saves routines and their versions (R1, R9).
class RoutineStore {
  RoutineStore(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  /// Adds a routine to the person's own day. It never creates a reminder (R13).
  ///
  /// [faith] is as in `RoutineDays.faith`.
  Future<String> add(RoutineDraft draft, {String? pack, String? faith}) =>
      _db.transaction(() async {
        final id = newId();
        final space = await ownSpace(_db);
        final last = _db.routines.sortOrder.max();
        final order = await (_db.selectOnly(
          _db.routines,
        )..addColumns([last])).map((row) => row.read(last)).getSingle();
        await _db
            .into(_db.routines)
            .insert(
              RoutinesCompanion.insert(
                id: id,
                spaceId: space,
                title: draft.name.trim(),
                icon: draft.kind.name,
                kind: draft.kind.name,
                unit: Value(draft.unit),
                colour: Value(draft.colour),
                pack: Value(pack),
                prayer: Value(faith),
                status: 'active',
                sortOrder: Value((order ?? -1) + 1),
                createdAt: _now,
                updatedAt: _now,
              ),
            );
        await _addVersion(id, draft, draft.start);
        if (draft.reminder != null) await writeReminder(_db, id, draft);
        await _queue(space, id);
        return id;
      });

  /// Adds what was chosen from a pack, all or nothing (R1). A reminder comes
  /// only with one of [reminders], which the person switched on.
  Future<void> addFromPack(
    Iterable<PackRoutine> routines, {
    required Day today,
    Map<String, DraftReminder> reminders = const {},
  }) => _db.transaction(() async {
    for (final routine in routines) {
      await add(
        routine.draft(today).copyWith(reminder: () => reminders[routine.key]),
        pack: routine.key,
        faith: routine.faith,
      );
    }
  });

  /// The pack routines that are still done, as in [PackRoutine.key].
  Stream<Set<String>> watchPackKeys() =>
      (_db.select(_db.routines)
            ..where((r) => r.pack.isNotNull() & r.status.equals('active')))
          .watch()
          .map((rows) => {for (final row in rows) row.pack!});

  Future<bool> hasAny() async =>
      await (_db.select(_db.routines)..limit(1)).getSingleOrNull() != null;

  Future<EditableRoutine> read(String id, {required Day today}) =>
      _db.transaction(() async {
        final routine = await _routine(id);
        final versions = await _versions(id);
        final latest = versions.last;
        final start = Day.parse(versions.first.fromDay);
        final event =
            await (_db.select(_db.events)
                  ..where((e) => e.routineId.equals(id))
                  ..limit(1))
                .getSingleOrNull();
        final amounts = latest.quickAdd;
        return (
          draft: RoutineDraft(
            name: routine.title,
            kind: TrackingKind.values.byName(routine.kind),
            target: latest.target,
            unit: routine.unit,
            steps: [
              if (latest.steps case final steps?)
                for (final step
                    in (jsonDecode(steps) as List).cast<Map<String, Object?>>())
                  (id: step['id']! as String, title: step['title']! as String),
            ],
            repeat: RepeatRule.decode(latest.repeat),
            slots: _slotsOf(latest),
            colour: routine.colour,
            start: start,
            until: switch (latest.untilDay) {
              final day? => Day.parse(day),
              null => null,
            },
            quickAmounts: [
              if (amounts != null)
                for (final amount in jsonDecode(amounts) as List)
                  (amount as num).toDouble(),
            ],
            reminder: await readReminder(_db, id, _slotsOf(latest)),
          ),
          hasStarted: start <= today,
          keepsKind: start < today || event != null,
        );
      });

  /// Saves an edit. Changes apply from today, and past days keep their old
  /// version (R9).
  Future<void> save(String id, RoutineDraft draft, {required Day today}) =>
      _db.transaction(() async {
        final routine = await _routine(id);
        final versions = await _versions(id);
        final before = await read(id, today: today);
        final from = before.hasStarted ? today : draft.start;
        final keepsKind = before.keepsKind;
        if (keepsKind && draft.kind.name != routine.kind) {
          throw ArgumentError('The type belongs to the past days too');
        }

        await (_db.update(_db.routines)..where((r) => r.id.equals(id))).write(
          RoutinesCompanion(
            title: Value(draft.name.trim()),
            colour: Value(draft.colour),
            kind: Value(draft.kind.name),
            unit: keepsKind ? const Value.absent() : Value(draft.unit),
            updatedAt: Value(_now),
          ),
        );
        if (!before.hasStarted || _changesPlan(before.draft, draft)) {
          await (_db.delete(_db.routineVersions)..where(
                (v) =>
                    v.routineId.equals(id) &
                    // A routine that has not begun has no past to keep.
                    (before.hasStarted
                        ? v.fromDay.isBiggerOrEqualValue('$from')
                        : const Constant(true)),
              ))
              .go();
          await _addVersion(id, draft, from);
          final old = versions.lastWhere(
            (v) => v.fromDay.compareTo('$today') <= 0,
            orElse: () => versions.last,
          );
          final places = matchSlots(_slotsOf(old), draft.timesInOrder);
          await _moveTodaysLogs(id, today, places);
          await moveReasons(_db, id, today, places);
          await moveTimers(_db, id, places);
        }
        if (draft.reminder != before.draft.reminder ||
            draft.timesInOrder.length != before.draft.timesInOrder.length) {
          await writeReminder(_db, id, draft);
        }
        await _queue(routine.spaceId, id);
      });

  /// Ends a routine and keeps all its history (R1). Today still counts when
  /// something was logged for it. Returns what brings it back.
  Future<Future<void> Function()> archive(String id, {required Day today}) =>
      _db.transaction(() async {
        final routine = await _routine(id);
        final versions = await _versions(id);
        final hasToday = (await liveEvents(
          _db,
          id,
          today,
        )).any((e) => e.slot >= 0);
        final last = '${hasToday ? today : today.addDays(-1)}';
        final kept = [
          for (final version in versions)
            if (version.fromDay.compareTo(last) <= 0) version,
        ];
        // Without a past day there is nothing to end, and nothing to show.
        if (kept.isNotEmpty) {
          final until = kept.last.untilDay;
          await _putVersions(id, [
            ...kept.take(kept.length - 1),
            if (until != null && until.compareTo(last) <= 0)
              kept.last
            else
              kept.last.copyWith(untilDay: Value(last)),
          ]);
        }
        await _setStatus(routine, 'archived');
        return () => _db.transaction(() async {
          await _putVersions(id, versions);
          await _setStatus(routine, 'active');
        });
      });

  /// Turns the whole prayer part off, Ramadan too. The history stays. Returns
  /// what brings it back.
  Future<Future<void> Function()> archivePrayers({
    required Day today,
  }) => _db.transaction(() async {
    final routines = await (_db.select(
      _db.routines,
    )..where((r) => r.prayer.isNotNull() & r.status.equals('active'))).get();
    final undo = [
      for (final routine in routines) await archive(routine.id, today: today),
    ];
    return () => _db.transaction(() async {
      for (final back in undo) {
        await back();
      }
    });
  });

  Future<void> _putVersions(String id, List<RoutineVersionRow> rows) async {
    await (_db.delete(
      _db.routineVersions,
    )..where((v) => v.routineId.equals(id))).go();
    for (final row in rows) {
      await _db.into(_db.routineVersions).insert(row);
    }
  }

  Future<void> _setStatus(RoutineRow routine, String status) async {
    await (_db.update(
      _db.routines,
    )..where((r) => r.id.equals(routine.id))).write(
      RoutinesCompanion(status: Value(status), updatedAt: Value(_now)),
    );
    await _queue(routine.spaceId, routine.id);
  }

  /// The colour used least, so routines are easy to tell apart.
  Future<String> freshColour(List<String> colours) async {
    final active = await (_db.select(
      _db.routines,
    )..where((r) => r.status.equals('active'))).get();
    int uses(String colour) => active.where((r) => r.colour == colour).length;
    return colours.reduce((a, b) => uses(b) < uses(a) ? b : a);
  }

  Future<RoutineRow> _routine(String id) =>
      (_db.select(_db.routines)..where((r) => r.id.equals(id))).getSingle();

  Future<List<RoutineVersionRow>> _versions(String id) =>
      (_db.select(_db.routineVersions)
            ..where((v) => v.routineId.equals(id))
            ..orderBy([(v) => OrderingTerm(expression: v.fromDay)]))
          .get();

  Future<void> _addVersion(String id, RoutineDraft draft, Day from) {
    final version = draft.versionFrom(from);
    return _db
        .into(_db.routineVersions)
        .insert(
          RoutineVersionsCompanion.insert(
            routineId: id,
            fromDay: '$from',
            repeat: version.repeat.encode(),
            target: Value(version.target),
            slots: jsonEncode([for (final s in version.slots) s.encode()]),
            steps: Value(_stepsOf(draft)),
            quickAdd: Value(_quickOf(draft)),
            untilDay: Value(version.until?.toString()),
          ),
        );
  }

  Future<void> _queue(String space, String id) => _db
      .into(_db.outbox)
      .insert(
        OutboxCompanion.insert(
          path: 'spaces/$space/routines/$id',
          payload: jsonEncode({'routine': id}),
        ),
      );

  /// A log belongs to the first, second or third time of its day. When the
  /// times change today, today's logs follow: each moved one is taken back and
  /// added again at its new place, because events are never edited.
  Future<void> _moveTodaysLogs(
    String id,
    Day today,
    Map<int, int> places,
  ) async {
    final now = _now;
    for (final event in await liveEvents(_db, id, today)) {
      // A make-up prayer has no place in the day.
      if (event.slot < 0) continue;
      final place = places[event.slot];
      if (place == event.slot) continue;
      await addEvent(
        _db,
        event
            .toCompanion(true)
            .copyWith(
              id: Value(newId()),
              action: const Value('void'),
              targetEvent: Value(event.id),
              amount: const Value(1),
              detail: const Value(null),
              doneAt: Value(now),
              loggedAt: Value(now),
            ),
      );
      if (place == null) continue;
      await addEvent(
        _db,
        event
            .toCompanion(true)
            .copyWith(
              id: Value(newId()),
              slot: Value(place),
              loggedAt: Value(now),
            ),
      );
    }
  }
}

List<SlotTime> _slotsOf(RoutineVersionRow row) => [
  for (final slot in jsonDecode(row.slots) as List)
    SlotTime.decode(slot as String),
];

String? _stepsOf(RoutineDraft draft) => draft.kind != TrackingKind.steps
    ? null
    : jsonEncode([
        for (final step in draft.writtenSteps)
          {'id': step.id, 'title': step.title},
      ]);

String? _quickOf(RoutineDraft draft) =>
    draft.kind != TrackingKind.count || draft.quickAmounts.isEmpty
    ? null
    : jsonEncode(draft.quickAmounts);

/// A new name or colour alone needs no new version.
bool _changesPlan(RoutineDraft before, RoutineDraft after) {
  List<Object?> plan(RoutineDraft draft) {
    final version = draft.versionFrom(draft.start);
    return [
      draft.kind,
      version.repeat.encode(),
      version.target,
      version.until,
      version.slots.map((s) => s.encode()).join(','),
      _stepsOf(draft),
      _quickOf(draft),
    ];
  }

  final (a, b) = (plan(before), plan(after));
  return Iterable<int>.generate(a.length).any((i) => a[i] != b[i]);
}
