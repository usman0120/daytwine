import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:meta/meta.dart';

/// How many of one prayer are left to make up (H5).
///
/// The balance is the number the person began with, plus what was missed from
/// that day on, minus what was made up from that day on.
@immutable
class MakeupBalance {
  const MakeupBalance({
    required this.opening,
    required this.missed,
    required this.madeUp,
  });

  static const none = MakeupBalance(opening: 0, missed: 0, madeUp: 0);

  final int opening;
  final int missed;
  final int madeUp;

  int get left {
    final left = opening + missed - madeUp;
    return left < 0 ? 0 : left;
  }

  MakeupBalance operator +(MakeupBalance other) => MakeupBalance(
    opening: opening + other.opening,
    missed: missed + other.missed,
    madeUp: madeUp + other.madeUp,
  );
}

/// The days from [since] until yesterday on which [judge] found the prayer
/// missed. A day that was excused or paused is not one.
int missedDays(DayJudge judge, Day since) {
  final first = judge.schedule.versions.first.from;
  var missed = 0;
  for (
    var day = since < first ? first : since;
    day < judge.today;
    day = day.addDays(1)
  ) {
    if (judge.resultOn(day).status == DayStatus.missed) missed++;
  }
  return missed;
}

/// How long it takes at [pace] a day.
int makeupDays(int left, int pace) => (left / pace).ceil();
