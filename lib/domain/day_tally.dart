import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

/// One routine as the summaries need it.
typedef RoutineRecord = ({String id, DayJudge judge, Prayer? prayer});

/// How many of the planned things were done.
///
/// Neutral days are left out (H9), and so is what is still open: it has not
/// been missed.
@immutable
class Tally {
  const Tally(this.done, this.total, {this.open = 0});

  factory Tally.of(Iterable<SlotResult> slots) {
    var done = 0;
    var total = 0;
    var open = 0;
    for (final slot in slots) {
      switch (slot.status) {
        case DayStatus.done:
          done++;
          total++;
        case DayStatus.partlyDone || DayStatus.missed:
          total++;
        case DayStatus.open || DayStatus.unknown:
          open++;
        case _ when slot.status.isNeutral:
        case _:
      }
    }
    return Tally(done, total, open: open);
  }

  static const none = Tally(0, 0);

  final int done;
  final int total;
  final int open;

  /// From 0 to 1. Null when nothing was planned.
  double? get part => total == 0 ? null : done / total;

  /// Everything that was planned is done.
  bool get isFull => total > 0 && done == total && open == 0;

  Tally operator +(Tally other) =>
      Tally(done + other.done, total + other.total, open: open + other.open);

  @override
  bool operator ==(Object other) =>
      other is Tally &&
      other.done == done &&
      other.total == total &&
      other.open == open;

  @override
  int get hashCode => Object.hash(done, total, open);

  @override
  String toString() => '$done of $total, $open open';
}

Tally tallyOn(Day day, Iterable<RoutineRecord> routines) => Tally.of([
  for (final routine in routines) ...routine.judge.resultOn(day).slots,
]);

/// The days from [from] to [to] together (H9, H10).
class PeriodSummary {
  PeriodSummary._(this.from, this.to, this.all, this.fullDays, this.byWeekday);

  factory PeriodSummary.of(
    Iterable<RoutineRecord> routines, {
    required Day from,
    required Day to,
  }) {
    var all = Tally.none;
    var fullDays = 0;
    final byWeekday = List.filled(8, Tally.none);
    for (var day = from; day <= to; day = day.addDays(1)) {
      final tally = tallyOn(day, routines);
      all += tally;
      byWeekday[day.weekday] += tally;
      if (tally.isFull) fullDays++;
    }
    return PeriodSummary._(from, to, all, fullDays, byWeekday);
  }

  final Day from;
  final Day to;
  final Tally all;
  final int fullDays;

  /// By weekday from 1, Monday, to 7. The first one is not used.
  final List<Tally> byWeekday;

  /// The weekday with the smallest share, when the days differ at all.
  int? get weakest {
    int? weakest;
    var lowest = 1.0;
    var highest = 0.0;
    for (var weekday = 1; weekday <= 7; weekday++) {
      final part = byWeekday[weekday].part;
      if (part == null) continue;
      if (part < lowest) (weakest, lowest) = (weekday, part);
      if (part > highest) highest = part;
    }
    return lowest < highest ? weakest : null;
  }
}

/// The day a routine began.
Day startOf(RoutineRecord routine) =>
    routine.judge.schedule.versions.first.from;

/// Whether amounts say more than days for this kind.
bool countsAmounts(RoutineRecord routine) => const {
  TrackingKind.count,
  TrackingKind.timer,
}.contains(routine.judge.schedule.kind);
