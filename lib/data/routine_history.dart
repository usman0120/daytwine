import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:drift/drift.dart';

/// Everything saved about one routine that decides its results.
class RoutineHistory {
  const RoutineHistory(this.schedule, this.entries, this.pauses);

  final RoutineSchedule schedule;
  final List<LogEntry> entries;
  final List<Pause> pauses;

  DayJudge judge({required Day today}) => DayJudge(
    schedule: schedule,
    entries: entries,
    pauses: pauses,
    today: today,
  );
}

Future<RoutineHistory> readRoutineHistory(AppDatabase db, String routineId) =>
    // One transaction, so a log saved in between cannot give a mixed picture.
    db.transaction(() async {
      final routine = await (db.select(
        db.routines,
      )..where((r) => r.id.equals(routineId))).getSingle();
      final versions = await (db.select(
        db.routineVersions,
      )..where((v) => v.routineId.equals(routineId))).get();
      final events = await (db.select(
        db.events,
      )..where((e) => e.routineId.equals(routineId))).get();
      final pauses =
          await (db.select(db.pauses)..where(
                (p) =>
                    p.spaceId.equals(routine.spaceId) &
                    (p.routineId.isNull() | p.routineId.equals(routineId)) &
                    (p.onlyPrayers.equals(0) |
                        Constant(routine.prayer != null)),
              ))
              .get();
      final kind = TrackingKind.values.byName(routine.kind);
      return RoutineHistory(
        RoutineSchedule(kind, versions.map(_version)),
        [for (final event in events) _entry(event, kind)],
        [
          for (final pause in pauses)
            Pause(Day.parse(pause.fromDay), _dayOrNull(pause.toDay)),
        ],
      );
    });

RoutineVersion _version(RoutineVersionRow row) => RoutineVersion(
  from: Day.parse(row.fromDay),
  until: _dayOrNull(row.untilDay),
  repeat: RepeatRule.decode(row.repeat),
  target: row.target,
  slots: (jsonDecode(row.slots) as List).length,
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
  targetId: row.targetEvent,
);

Day? _dayOrNull(String? text) => text == null ? null : Day.parse(text);
