import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/domain/patterns.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = Day(2027, 1, 26);

  Goal goal(double amount, {Day? from, Day? to}) => Goal(
    id: 'g',
    routineId: 'r',
    amount: amount,
    from: from ?? Day(2027, 1, 1),
    to: to ?? Day(2027, 1, 31),
  );

  DayResult amount(double value, [DayStatus status = DayStatus.partlyDone]) =>
      DayResult(status, slots: [SlotResult(status, amount: value, target: 30)]);

  GoalProgress progress(
    Goal goal,
    DayResult Function(Day day) resultOn, {
    TrackingKind kind = TrackingKind.timer,
    Day? on,
  }) =>
      GoalProgress.of(goal, kind: kind, resultOn: resultOn, today: on ?? today);

  test('minutes add up, also from days that were not finished (R12)', () {
    final study = progress(goal(1200), (day) => amount(day.day == 3 ? 0 : 24));
    expect(study.total, 25 * 24);
    expect(study.part, 0.5);
    expect(study.daysLeft, 6);
    expect(study.eachDay, 100);
    expect(study.state, GoalState.open);
  });

  test('an excused day keeps what was done on it', () {
    final study = progress(
      goal(100),
      (day) => day.day == 2 ? amount(40, DayStatus.excused) : amount(0),
    );
    expect(study.total, 40);
  });

  test('a tick counts finished days only', () {
    final fajr = progress(
      goal(25),
      (day) => DayResult(day.day.isEven ? DayStatus.done : DayStatus.missed),
      kind: TrackingKind.tick,
    );
    expect(fajr.total, 13);
    expect(fajr.left, 12);
  });

  test('it knows the day on which it was reached, and stays reached', () {
    final read = progress(goal(100), (day) => amount(30), on: Day(2027, 3, 1));
    expect(read.reachedOn, Day(2027, 1, 4));
    expect(read.state, GoalState.reached);
    expect(read.total, 31 * 30);
    expect(read.part, 1);
  });

  test('small parts reach the goal exactly', () {
    final small = progress(goal(1), (day) => amount(0.1));
    expect(small.reachedOn, Day(2027, 1, 10));
  });

  test('it ends quietly on its last day', () {
    Goal due(Day to) => goal(9999, to: to);
    expect(progress(due(today), (_) => amount(1)).state, GoalState.open);
    expect(progress(due(today), (_) => amount(1)).daysLeft, 1);
    final over = progress(due(today.addDays(-1)), (_) => amount(1));
    expect((over.state, over.daysLeft), (GoalState.ended, 0));
  });

  test('periods start with what was already logged', () {
    expect(daysOfPeriod(GoalPeriod.month, Day(2027, 2, 14)), (
      from: Day(2027, 2, 1),
      to: Day(2027, 2, 28),
    ));
    expect(daysOfPeriod(GoalPeriod.threeMonths, Day(2027, 12, 14)), (
      from: Day(2027, 12, 1),
      to: Day(2028, 2, 29),
    ));
    expect(daysOfPeriod(GoalPeriod.year, today).to, Day(2027, 12, 31));
  });

  group('missed pattern (H4)', () {
    MissedPattern? find(bool Function(Day day) isMissed, {Day? start}) =>
        MissedPattern.find(
          start: start ?? Day(2026, 11, 1),
          today: today,
          resultOn: (day) =>
              DayResult(isMissed(day) ? DayStatus.missed : DayStatus.done),
        );
    bool sunday(Day day) => day.weekday == DateTime.sunday;

    test('names the weekday', () {
      final found = find(sunday)!;
      expect((found.weekday, found.misses, found.allMisses), (7, 8, 8));
    });

    test('needs four weeks of data', () {
      expect(find(sunday, start: today.addDays(-27)), isNull);
      expect(find(sunday, start: today.addDays(-28)), isNotNull);
    });

    test('needs three matching misses', () {
      bool lately(Day day, int weeks) =>
          sunday(day) && day > today.addDays(-7 * weeks);
      expect(find((day) => lately(day, 2)), isNull);
      expect(find((day) => lately(day, 3))!.misses, 3);
    });

    test('says nothing when misses are spread out', () {
      expect(find((day) => day.day.isEven), isNull);
      expect(find((_) => false), isNull);
    });
  });

  test('the usual time leaves out rare ones', () {
    expect(usualTime([300, 301, 302, 303]), isNull);
    expect(usualTime([305, 301, 303, 302, 304]), (from: 301, to: 305));
    expect(usualTime([600, 300, 301, 302, 303, 304, 305, 306, 307, 100]), (
      from: 300,
      to: 307,
    ));
  });
}
