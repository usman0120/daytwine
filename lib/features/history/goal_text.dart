import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/domain/routine_schedule.dart';

/// The words of a goal.
class GoalText {
  const GoalText(this._text, this._goal);

  final AppText _text;
  final GoalOfRoutine _goal;

  GoalProgress get _progress => _goal.progress;
  TrackingKind get _kind => _goal.routine.judge.schedule.kind;

  /// Such as "Study 20 hours" or "Fajr on 25 days".
  String get title => goalAddsAmounts(_kind)
      ? _text.goalWithAmount(
          _goal.routine.title,
          _amount(_progress.goal.amount),
        )
      : _text.goalOnDays(_progress.goal.amount.round(), _goal.routine.title);

  /// Such as "12 of 20 hours".
  String get soFar {
    final goal = _progress.goal.amount;
    return switch (_kind) {
      TrackingKind.timer => _text.ofHours(
        _hours(_progress.total),
        _hours(goal),
      ),
      TrackingKind.count => countText(
        _text,
        _progress.total,
        goal,
        _goal.routine.unit,
      ),
      _ => _text.ofDays(
        numberText(_text, _progress.total),
        numberText(_text, goal),
      ),
    };
  }

  /// What is left, or how it ended. It never blames.
  String get line => switch (_progress.state) {
    GoalState.reached => _text.reachedOnDate(
      dateText(_text, _progress.reachedOn!, withYear: false),
    ),
    GoalState.ended => _text.endedOnDate(
      dateText(_text, _progress.goal.to, withYear: false),
    ),
    GoalState.open when goalAddsAmounts(_kind) => _text.goalDaysLeft(
      _progress.daysLeft,
      _amount(_progress.eachDay.ceilToDouble()),
    ),
    GoalState.open => _text.goalDaysToGo(
      _progress.daysLeft,
      _progress.left.ceil(),
    ),
  };

  String _amount(double amount) => switch ((_kind, _goal.routine.unit)) {
    (TrackingKind.timer, _) => minutesText(_text, amount.round()),
    (_, null || '') => numberText(_text, amount),
    (_, final unit?) => _text.amountWithUnit(
      numberText(_text, amount),
      unitName(_text, unit),
    ),
  };

  /// Whole hours stay whole, others get one digit.
  String _hours(double minutes) =>
      numberText(_text, (minutes / 6).floorToDouble() / 10);
}
