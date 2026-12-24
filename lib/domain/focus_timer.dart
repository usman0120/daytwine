import 'package:daytwine/domain/day.dart';
import 'package:meta/meta.dart';

/// A timer that counts while the app is closed.
///
/// It keeps only when it was started, so nothing has to run in the
/// background.
@immutable
class FocusTimer {
  const FocusTimer({
    required this.day,
    required this.goal,
    this.before = Duration.zero,
    this.runningSince,
  });

  factory FocusTimer.fromJson(Map<String, Object?> json) => FocusTimer(
    day: Day.parse(json['day']! as String),
    goal: json['goal']! as int,
    before: Duration(seconds: json['before']! as int),
    runningSince: switch (json['since']) {
      final int seconds => DateTime.fromMillisecondsSinceEpoch(
        seconds * 1000,
        isUtc: true,
      ),
      _ => null,
    },
  );

  /// A forgotten timer stops counting here.
  static const longest = Duration(hours: 12);

  /// The day it was started on, which is where its minutes are saved.
  final Day day;

  /// Minutes to fill the dial. Reaching it stops nothing.
  final int goal;

  /// What was counted before the last pause.
  final Duration before;

  /// In UTC. Null while paused.
  final DateTime? runningSince;

  bool get isRunning => runningSince != null;

  Duration elapsed(DateTime now) {
    var total = before;
    if (runningSince case final since?) {
      final running = now.difference(since);
      // The phone's clock may have been set back.
      if (!running.isNegative) total += running;
    }
    return total > longest ? longest : total;
  }

  /// Whole minutes to save. Under half a minute there is nothing to save.
  int minutes(DateTime now) => (elapsed(now).inSeconds / 60).round();

  FocusTimer start(DateTime now) => isRunning
      ? this
      : FocusTimer(day: day, goal: goal, before: before, runningSince: now);

  FocusTimer pause(DateTime now) =>
      FocusTimer(day: day, goal: goal, before: elapsed(now));

  FocusTimer withGoal(int goal) => FocusTimer(
    day: day,
    goal: goal,
    before: before,
    runningSince: runningSince,
  );

  Map<String, Object?> toJson() => {
    'day': '$day',
    'goal': goal,
    'before': before.inSeconds,
    if (runningSince case final since?)
      'since': since.millisecondsSinceEpoch ~/ 1000,
  };
}
