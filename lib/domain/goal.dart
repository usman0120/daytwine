import 'dart:math' as math;

import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

/// Something to reach between two dates (R12).
@immutable
class Goal {
  Goal({
    required this.id,
    required this.routineId,
    required this.amount,
    required this.from,
    required this.to,
  }) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(amount, 'amount');
    }
    if (to < from) throw ArgumentError('A goal cannot end before it starts');
  }

  final String id;
  final String routineId;

  /// Minutes for a timer, the routine's own unit for a count, else days.
  final double amount;
  final Day from;

  /// The last day, included.
  final Day to;
}

/// Whether a goal adds up amounts. The other types count finished days.
bool goalAddsAmounts(TrackingKind kind) =>
    kind == TrackingKind.count || kind == TrackingKind.timer;

enum GoalState { open, reached, ended }

/// How far a goal is. Always calculated from the logs, never saved.
@immutable
class GoalProgress {
  const GoalProgress._({
    required this.goal,
    required this.total,
    required this.reachedOn,
    required this.daysLeft,
  });

  /// [resultOn] must know every day of the goal.
  factory GoalProgress.of(
    Goal goal, {
    required TrackingKind kind,
    required DayResult Function(Day day) resultOn,
    required Day today,
  }) {
    var total = 0.0;
    Day? reachedOn;
    final last = goal.to < today ? goal.to : today;
    for (var day = goal.from; day <= last; day = day.addDays(1)) {
      final result = resultOn(day);
      if (goalAddsAmounts(kind)) {
        // A part that was done counts, even on a day that was excused.
        total += result.slots.fold(0, (sum, slot) => sum + slot.amount);
      } else if (result.status == DayStatus.done) {
        total++;
      }
      // Ten times 0.1 is a little under 1 in a computer.
      if (reachedOn == null && total >= goal.amount - 1e-6) reachedOn = day;
    }
    return GoalProgress._(
      goal: goal,
      total: total,
      reachedOn: reachedOn,
      daysLeft: math.max(0, goal.to.daysSince(today) + 1),
    );
  }

  final Goal goal;
  final double total;

  /// The first day on which there was enough.
  final Day? reachedOn;

  /// Today is one of them.
  final int daysLeft;

  double get left => math.max(0, goal.amount - total);
  double get part => (total / goal.amount).clamp(0, 1);

  /// What each day that is left needs.
  double get eachDay => daysLeft == 0 ? left : left / daysLeft;

  GoalState get state => reachedOn != null
      ? GoalState.reached
      : daysLeft == 0
      ? GoalState.ended
      : GoalState.open;
}

enum GoalPeriod { month, threeMonths, year }

/// Starts with what was already logged in this month or year.
({Day from, Day to}) daysOfPeriod(GoalPeriod period, Day today) {
  Day endOf(int year, int month) {
    final first = DateTime.utc(year, month);
    return Day(
      first.year,
      first.month,
      Day.daysInMonth(first.year, first.month),
    );
  }

  final month = Day(today.year, today.month, 1);
  return switch (period) {
    GoalPeriod.month => (from: month, to: endOf(today.year, today.month)),
    GoalPeriod.threeMonths => (
      from: month,
      to: endOf(today.year, today.month + 2),
    ),
    GoalPeriod.year => (
      from: Day(today.year, 1, 1),
      to: Day(today.year, 12, 31),
    ),
  };
}
