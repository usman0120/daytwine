import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

enum StreakUnit { days, weeks }

/// Current streak, best streak and 30-day consistency (H3).
@immutable
class Streaks {
  const Streaks({
    required this.unit,
    required this.current,
    required this.best,
    required this.doneRecently,
    required this.dueRecently,
  });

  /// [resultOn] may read saved results, as long as days that have closed since
  /// then were worked out again.
  factory Streaks.of({
    required RoutineSchedule schedule,
    required DayResult Function(Day day) resultOn,
    required Day today,
    required int firstWeekday,
  }) {
    // Days and weeks cannot be added together, so the count starts again when
    // a routine changes between them.
    final started = schedule.versions.where((v) => v.from <= today).toList();
    final byWeek = (started.isEmpty ? schedule.versions.first : started.last)
        .repeat
        .isJudgedByWeek;
    final unit = byWeek ? StreakUnit.weeks : StreakUnit.days;
    var first = started.length;
    while (first > 0 && started[first - 1].repeat.isJudgedByWeek == byWeek) {
      first--;
    }
    if (first == started.length) {
      return Streaks(
        unit: unit,
        current: 0,
        best: 0,
        doneRecently: 0,
        dueRecently: 0,
      );
    }
    final start = started[first].from;
    final count = _Count(recentFrom: today.addDays(-29));
    if (byWeek) {
      for (
        var week = start.weekStart(firstWeekday);
        week <= today;
        week = week.addDays(7)
      ) {
        count.add(
          week.addDays(6),
          _judgeWeek(week, start, schedule, resultOn, today),
        );
      }
    } else {
      for (var day = start; day <= today; day = day.addDays(1)) {
        count.add(day, switch (resultOn(day).status) {
          DayStatus.done => true,
          DayStatus.partlyDone || DayStatus.missed => false,
          _ => null,
        });
      }
    }
    return Streaks(
      unit: unit,
      current: count.current,
      best: count.best,
      doneRecently: count.done,
      dueRecently: count.due,
    );
  }

  final StreakUnit unit;
  final int current;
  final int best;

  /// Done days or weeks in the last 30 days, today included.
  final int doneRecently;

  /// The days or weeks that counted in the same time.
  final int dueRecently;

  /// From 0 to 1, or null when nothing was due.
  double? get consistency =>
      dueRecently == 0 ? null : doneRecently / dueRecently;

  /// True when the week was done, false when it fell short, and null when it
  /// is open, neutral or not known yet.
  static bool? _judgeWeek(
    Day week,
    Day start,
    RoutineSchedule schedule,
    DayResult Function(Day day) resultOn,
    Day today,
  ) {
    var done = 0;
    var resting = 0;
    var isSettled = week.addDays(6) < today;
    int? needed;
    for (var i = 0; i < 7; i++) {
      final day = week.addDays(i);
      final status = day < start ? DayStatus.notDue : resultOn(day).status;
      switch (status) {
        case DayStatus.done:
          done++;
        case DayStatus.skipped ||
            DayStatus.excused ||
            DayStatus.paused ||
            DayStatus.notDue:
          resting++;
        case DayStatus.open || DayStatus.unknown:
          isSettled = false;
        case DayStatus.free || DayStatus.partlyDone || DayStatus.missed:
      }
      // After an edit in the middle of a week, the easier target counts.
      final repeat = day < start ? null : schedule.versionOn(day)?.repeat;
      if (repeat is TimesPerWeek && repeat.times < (needed ?? 8)) {
        needed = repeat.times;
      }
    }
    if (needed == null) return null;
    if (done >= needed) return true;
    // A resting day covers one of the times, so an excuse never ends a streak.
    if (!isSettled || done + resting >= needed) return null;
    return false;
  }
}

class _Count {
  _Count({required this.recentFrom});

  final Day recentFrom;
  int current = 0;
  int best = 0;
  int done = 0;
  int due = 0;

  /// Adds a day, or a week that ends on [lastDay]. Null counts for nothing.
  void add(Day lastDay, bool? isDone) {
    if (isDone == null) return;
    current = isDone ? current + 1 : 0;
    if (current > best) best = current;
    if (lastDay < recentFrom) return;
    due++;
    if (isDone) done++;
  }
}
