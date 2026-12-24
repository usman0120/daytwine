import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';

/// One circle on the day line: a routine at one of its times.
class TodayRow {
  const TodayRow({
    required this.routine,
    required this.version,
    required this.key,
    required this.result,
  });

  final RoutineDays routine;

  /// The version that applied on this day.
  final RoutineVersion version;
  final DaySlot key;
  final SlotResult result;

  TrackingKind get kind => routine.judge.schedule.kind;
  SlotTime get time => version.slots[key.slot];
  bool get isDone => result.status == DayStatus.done;

  /// From 0 to 1, for its part of the day bar.
  double get fill {
    if (isDone) return 1;
    // A late clock time has minutes, not progress.
    if (kind == TrackingKind.clock || result.status.isNeutral) return 0;
    return (result.amount / result.target).clamp(0, 1);
  }
}

/// How many of a day's circles were done. Neutral ones are left out.
typedef DayCount = ({int done, int total});

/// The rows of [day] in time order.
List<TodayRow> rowsOn(Day day, List<RoutineDays> routines) {
  final rows = [
    for (final routine in routines)
      if (routine.judge.schedule.versionOn(day) case final version?)
        for (final (slot, result) in routine.judge.resultOn(day).slots.indexed)
          TodayRow(
            routine: routine,
            version: version,
            key: (routineId: routine.id, day: day, slot: slot),
            result: result,
          ),
  ];
  // The person's own order decides between routines at the same time.
  final places = {for (final (i, row) in rows.indexed) row: i};
  return rows..sort((a, b) {
    final byTime = a.time.order.compareTo(b.time.order);
    return byTime != 0 ? byTime : places[a]!.compareTo(places[b]!);
  });
}

DayCount countOf(List<TodayRow> rows) => (
  done: rows.where((row) => row.isDone).length,
  total: rows.where((row) => !row.result.status.isNeutral).length,
);
