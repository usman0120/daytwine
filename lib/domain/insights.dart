import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/patterns.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

/// Something the person's own records show (H10). It always carries the
/// numbers it is based on.
@immutable
sealed class Insight {
  const Insight(this.routineId);

  final String routineId;
}

/// Mostly missed on one weekday.
class MissedOn extends Insight {
  const MissedOn(super.routineId, this.pattern);

  final MissedPattern pattern;
}

/// Reached more often when it was done before [minutes].
class BetterEarly extends Insight {
  const BetterEarly(super.routineId, this.minutes, this.early, this.late);

  /// After midnight.
  final int minutes;
  final Tally early;
  final Tally late;
}

/// More than in the period before.
class Improving extends Insight {
  const Improving(
    super.routineId,
    this.before,
    this.now, {
    required this.inAmounts,
  });

  /// The usual amount of a day, or the share of days from 0 to 1.
  final double before;
  final double now;
  final bool inAmounts;
}

/// Less than this says nothing yet: "More to see soon".
const leastDaysForInsights = 28;

/// What stands out between [from] and [today], the clearest of each kind
/// first. The days before [from] of the same number are only compared with.
List<Insight> findInsights(
  Iterable<RoutineRecord> routines, {
  required Day from,
  required Day today,
  required ZoneRules zone,
}) {
  final missed = <MissedOn>[];
  final early = <BetterEarly>[];
  final better = <Improving>[];
  for (final routine in routines) {
    final start = startOf(routine);
    if (today.daysSince(start) < leastDaysForInsights) continue;
    final pattern = MissedPattern.find(
      start: start,
      today: today,
      since: from < start ? start : from,
      resultOn: routine.judge.resultOn,
    );
    if (pattern != null) missed.add(MissedOn(routine.id, pattern));
    if (_betterEarly(routine, from, today, zone) case final found?) {
      early.add(found);
    }
    if (_improving(routine, from, today) case final found?) better.add(found);
  }
  missed.sort((a, b) => b.pattern.misses.compareTo(a.pattern.misses));
  early.sort((a, b) => _gap(b).compareTo(_gap(a)));
  better.sort((a, b) => (b.now / b.before).compareTo(a.now / a.before));
  return [...missed.take(2), ...early.take(1), ...better.take(2)];
}

double _gap(BetterEarly found) => found.early.part! - found.late.part!;

/// Only for what can be begun and not finished. For others a day without a
/// log has no time.
BetterEarly? _betterEarly(
  RoutineRecord routine,
  Day from,
  Day today,
  ZoneRules zone,
) {
  const least = 5;
  if (!const {
    TrackingKind.timer,
    TrackingKind.steps,
  }.contains(routine.judge.schedule.kind)) {
    return null;
  }
  final tries = <(int, bool)>[];
  for (var day = from; day < today; day = day.addDays(1)) {
    for (final slot in routine.judge.resultOn(day).slots) {
      final at = slot.doneAt;
      // What was entered later has no true time.
      if (at == null || slot.addedLater) continue;
      if (slot.status != DayStatus.done &&
          slot.status != DayStatus.partlyDone) {
        continue;
      }
      tries.add((minutesInto(day, at, zone), slot.status == DayStatus.done));
    }
  }
  BetterEarly? best;
  for (var hour = 6; hour <= 23; hour++) {
    Tally of(Iterable<(int, bool)> some) =>
        Tally(some.where((t) => t.$2).length, some.length);
    final early = of(tries.where((t) => t.$1 < hour * 60));
    final late = of(tries.where((t) => t.$1 >= hour * 60));
    if (early.total < least || late.total < least) continue;
    final found = BetterEarly(routine.id, hour * 60, early, late);
    if (_gap(found) < 0.3) continue;
    if (best == null || _gap(found) > _gap(best)) best = found;
  }
  return best;
}

Improving? _improving(RoutineRecord routine, Day from, Day today) {
  final days = today.daysSince(from) + 1;
  final least = days < 14 ? 5 : 7;
  final before = from.addDays(-days);
  // A period that began later cannot be compared.
  if (startOf(routine) > before) return null;
  if (countsAmounts(routine)) {
    double? usual(Day first, Day last) {
      var total = 0.0;
      var count = 0;
      for (var day = first; day <= last; day = day.addDays(1)) {
        final result = routine.judge.resultOn(day);
        if (result.status.isNeutral || result.status == DayStatus.open) {
          continue;
        }
        total += result.amount;
        count++;
      }
      return count < least ? null : total / count;
    }

    final (old, now) = (usual(before, from.addDays(-1)), usual(from, today));
    if (old == null || now == null || old < 1) return null;
    return now >= old * 1.2 && now.round() > old.round()
        ? Improving(routine.id, old, now, inAmounts: true)
        : null;
  }
  Tally share(Day first, Day last) =>
      PeriodSummary.of([routine], from: first, to: last).all;
  final (old, now) = (share(before, from.addDays(-1)), share(from, today));
  if (old.total < least || now.total < least || old.done == 0) return null;
  return now.part! - old.part! >= 0.15
      ? Improving(routine.id, old.part!, now.part!, inAmounts: false)
      : null;
}
