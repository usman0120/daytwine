import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:meta/meta.dart';

/// One routine of someone, only what is needed to compare two people.
typedef SharedRoutine = ({String title, String? pack, DayJudge judge});

/// A routine that two people both do (S12). It counts the days on which both
/// did it, which nobody loses again.
@immutable
class Together {
  const Together({
    required this.title,
    required this.days,
    required this.mineToday,
    required this.theirsToday,
  });

  final String title;
  final List<Day> days;
  final bool mineToday;
  final bool theirsToday;

  /// The routines that are in both plans, the most days first. The same one
  /// comes from the same pack, or has the same name.
  static List<Together> of(
    Iterable<SharedRoutine> mine,
    Iterable<SharedRoutine> theirs, {
    required Day myToday,
    required Day theirToday,
  }) {
    final free = theirs.toList();
    final pairs = <Together>[];
    for (final my in mine) {
      final at = free.indexWhere(
        (t) => (my.pack != null && t.pack == my.pack) || t.title == my.title,
      );
      if (at < 0) continue;
      final their = free.removeAt(at);
      bool isDone(SharedRoutine routine, Day day) =>
          routine.judge.resultOn(day).status == DayStatus.done;
      final last = myToday < theirToday ? myToday : theirToday;
      final (a, b) = (
        my.judge.schedule.versions.first.from,
        their.judge.schedule.versions.first.from,
      );
      pairs.add(
        Together(
          title: my.title,
          days: [
            for (var day = a < b ? b : a; day <= last; day = day.addDays(1))
              if (isDone(my, day) && isDone(their, day)) day,
          ],
          mineToday: isDone(my, myToday),
          theirsToday: isDone(their, theirToday),
        ),
      );
    }
    return pairs..sort((a, b) => b.days.length.compareTo(a.days.length));
  }

  /// The next number of days to look forward to.
  static int nextGoal(int days) =>
      goals.where((g) => g > days).firstOrNull ?? goals.last;

  static const goals = [14, 30, 100, 365];
}
