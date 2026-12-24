import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';

typedef RoutineWeek = ({String id, Tally tally});

/// One finished week with one strength and one thing to look at (J4).
class WeekRecap {
  const WeekRecap._({
    required this.from,
    required this.days,
    required this.steady,
    required this.look,
    required this.bestDay,
  });

  factory WeekRecap.of(Iterable<RoutineRecord> routines, {required Day from}) {
    final days = [
      for (var i = 0; i < 7; i++) tallyOn(from.addDays(i), routines),
    ];
    final weeks = <RoutineWeek>[
      for (final routine in routines)
        (
          id: routine.id,
          tally: Tally.of([
            for (var i = 0; i < 7; i++)
              ...routine.judge.resultOn(from.addDays(i)).slots,
          ]),
        ),
      // Once or twice says nothing about a week.
    ].where((week) => week.tally.total >= 3).toList();
    // The first of two equal ones stays, which is the person's own order.
    RoutineWeek? steady;
    RoutineWeek? look;
    for (final week in weeks) {
      final part = week.tally.part!;
      if (part > 0 &&
          (steady == null ||
              part > steady.tally.part! ||
              (part == steady.tally.part! &&
                  week.tally.total > steady.tally.total))) {
        steady = week;
      }
      if (part < 1 && (look == null || part < look.tally.part!)) look = week;
    }
    int? best;
    for (final (i, day) in days.indexed) {
      if (day.done == 0) continue;
      if (best == null || day.part! > days[best].part!) best = i;
    }
    return WeekRecap._(
      from: from,
      days: days,
      steady: steady,
      look: look?.id == steady?.id ? null : look,
      bestDay: best == null ? null : from.addDays(best),
    );
  }

  final Day from;

  /// Seven, beginning with [from].
  final List<Tally> days;
  final RoutineWeek? steady;
  final RoutineWeek? look;
  final Day? bestDay;

  Day get to => from.addDays(6);
  Tally get all => days.fold(Tally.none, (sum, day) => sum + day);
}
