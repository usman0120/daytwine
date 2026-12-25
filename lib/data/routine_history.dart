import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:drift/drift.dart';

/// Everything saved about one routine that decides its results.
class RoutineHistory {
  const RoutineHistory(this.schedule, this.entries, this.pauses);

  final RoutineSchedule schedule;
  final List<LogEntry> entries;
  final List<Pause> pauses;

  /// [openFrom] is yesterday while its Isha can still be prayed.
  /// [knownBefore] is for a helper's phone, which may not have every day yet.
  DayJudge judge({required Day today, Day? openFrom, Day? knownBefore}) =>
      DayJudge(
        schedule: schedule,
        entries: entries,
        pauses: pauses,
        today: today,
        openFrom: openFrom,
        knownBefore: knownBefore,
      );
}

Future<RoutineHistory> readRoutineHistory(AppDatabase db, String routineId) =>
    db.transaction(() async {
      final routine = await (db.select(
        db.routines,
      )..where((r) => r.id.equals(routineId))).getSingle();
      return (await readHistories(db, [routine]))[routineId]!;
    });

/// The history of each routine by its ID, with the entries of all days or
/// only from [from] to [to].
///
/// Call it in a transaction, so a log saved in between cannot give a mixed
/// picture. A routine that has no version yet is left out.
Future<Map<String, RoutineHistory>> readHistories(
  AppDatabase db,
  List<RoutineRow> routines, {
  Day? from,
  Day? to,
}) async {
  final ids = [for (final routine in routines) routine.id];
  final versions = await (db.select(
    db.routineVersions,
  )..where((v) => v.routineId.isIn(ids))).get();
  final events =
      await (db.select(db.events)..where(
            (e) =>
                e.routineId.isIn(ids) &
                (from == null
                    ? const Constant(true)
                    : e.day.isBiggerOrEqualValue('$from')) &
                (to == null
                    ? const Constant(true)
                    : e.day.isSmallerOrEqualValue('$to')),
          ))
          .get();
  final pauses = await (db.select(
    db.pauses,
  )..where((p) => p.spaceId.isIn({for (final r in routines) r.spaceId}))).get();

  final versionsOf = _groupBy(versions, (v) => v.routineId);
  final confirmed = confirmedEvents(events);
  final eventsOf = _groupBy([
    for (final event in events)
      // What waits for a parent does not count yet (S13).
      if (event.actorUid != DayLog.child || confirmed.contains(event.id)) event,
  ], (e) => e.routineId);
  return {
    for (final routine in routines)
      if (versionsOf[routine.id] case final own?)
        routine.id: RoutineHistory(
          RoutineSchedule(_kindOf(routine), own.map(_version)),
          [
            for (final event in eventsOf[routine.id] ?? const <EventRow>[])
              _entry(event, _kindOf(routine)),
          ],
          [
            for (final pause in pauses)
              if (_covers(pause, routine))
                Pause(Day.parse(pause.fromDay), _dayOrNull(pause.toDay)),
          ],
        ),
  };
}

/// The entries a parent agreed with and did not take that back.
Set<String> confirmedEvents(List<EventRow> events) {
  final undone = {
    for (final e in events)
      if (e.action == 'void') e.targetEvent,
  };
  return {
    for (final e in events)
      if (e.action == 'confirm' && !undone.contains(e.id)) ?e.targetEvent,
  };
}

Map<String, List<T>> _groupBy<T>(List<T> rows, String Function(T row) key) {
  final groups = <String, List<T>>{};
  for (final row in rows) {
    groups.putIfAbsent(key(row), () => []).add(row);
  }
  return groups;
}

bool _covers(PauseRow pause, RoutineRow routine) =>
    pause.spaceId == routine.spaceId &&
    (pause.routineId == null || pause.routineId == routine.id) &&
    (pause.onlyPrayers == 0 ||
        // Reading the Quran goes on in a pause from prayer and fasting (P7).
        (routine.prayer != null && routine.prayer != FaithItem.quran));

TrackingKind _kindOf(RoutineRow routine) =>
    TrackingKind.values.byName(routine.kind);

RoutineVersion _version(RoutineVersionRow row) => RoutineVersion(
  from: Day.parse(row.fromDay),
  until: _dayOrNull(row.untilDay),
  repeat: RepeatRule.decode(row.repeat),
  target: row.target,
  slots: [
    for (final slot in jsonDecode(row.slots) as List)
      SlotTime.decode(slot as String),
  ],
  steps: [
    if (row.steps case final steps?)
      for (final step in jsonDecode(steps) as List)
        (step as Map<String, Object?>)['id']! as String,
  ],
);

LogEntry _entry(EventRow row, TrackingKind kind) => LogEntry(
  id: row.id,
  day: Day.parse(row.day),
  slot: row.slot,
  action: switch (row.action) {
    'done' => LogAction.done,
    'skip' => LogAction.skip,
    'excuse' => LogAction.excuse,
    'void' => LogAction.undo,
    'confirm' => LogAction.confirm,
    // The table refuses anything else. The action is safe to name.
    _ => throw StateError('Unknown action ${row.action}'),
  },
  amount: row.amount,
  step: kind == TrackingKind.steps ? row.detail : null,
  inCongregation:
      kind == TrackingKind.tick && row.detail == DayLog.congregation,
  targetId: row.targetEvent,
  doneAt: DateTime.fromMillisecondsSinceEpoch(row.doneAt * 1000, isUtc: true),
  addedLater: row.source == 'later',
);

Day? _dayOrNull(String? text) => text == null ? null : Day.parse(text);
