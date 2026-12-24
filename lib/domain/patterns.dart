import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:meta/meta.dart';

/// A weekday on which a routine is missed mostly (H4).
@immutable
class MissedPattern {
  const MissedPattern({
    required this.weekday,
    required this.misses,
    required this.allMisses,
  });

  /// Monday is 1 and Sunday is 7.
  final int weekday;

  /// Misses on that weekday, out of [allMisses].
  final int misses;
  final int allMisses;

  /// Less than this says nothing yet.
  static const leastDays = 28;
  static const leastMisses = 3;

  /// The time that is looked at. An older habit may be gone.
  static const _lookBack = 56;

  /// Null until there is enough to say something true. Without [since] it
  /// looks at the last eight weeks.
  static MissedPattern? find({
    required Day start,
    required Day today,
    required DayResult Function(Day day) resultOn,
    Day? since,
  }) {
    if (today.daysSince(start) < leastDays) return null;
    final counts = List.filled(8, 0);
    var all = 0;
    final from = since ?? today.addDays(-_lookBack);
    for (
      var day = from < start ? start : from;
      day < today;
      day = day.addDays(1)
    ) {
      if (resultOn(day).status != DayStatus.missed) continue;
      counts[day.weekday]++;
      all++;
    }
    var worst = 1;
    for (var weekday = 2; weekday <= 7; weekday++) {
      if (counts[weekday] > counts[worst]) worst = weekday;
    }
    final misses = counts[worst];
    // "Mostly" is more than half of them.
    return misses < leastMisses || misses * 2 <= all
        ? null
        : MissedPattern(weekday: worst, misses: misses, allMisses: all);
  }
}

/// The part of the day in which a routine is usually done, in minutes after
/// midnight. Null while there are too few times to tell.
///
/// One day out of ten at each end is left out.
({int from, int to})? usualTime(Iterable<int> minutes) {
  final sorted = minutes.toList()..sort();
  if (sorted.length < 5) return null;
  final cut = sorted.length ~/ 10;
  return (from: sorted[cut], to: sorted[sorted.length - 1 - cut]);
}
