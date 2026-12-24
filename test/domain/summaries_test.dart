import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/insights.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/week_recap.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

class _Utc implements ZoneRules {
  @override
  Duration offsetAt(DateTime utc) => Duration.zero;
}

void main() {
  // A Friday, and the first day of every routine here.
  final start = Day(2027, 1, 1);

  RoutineRecord routine(
    List<LogEntry> entries, {
    required Day today,
    String id = 'a',
    TrackingKind kind = TrackingKind.tick,
    num target = 1,
    Prayer? prayer,
    List<Pause> pauses = const [],
  }) => (
    id: id,
    prayer: prayer,
    judge: DayJudge(
      schedule: RoutineSchedule(kind, [from('$start', target: target)]),
      entries: entries,
      today: today,
      pauses: pauses,
    ),
  );

  /// One log on each of the [count] days from [from] on, except [without].
  List<LogEntry> daily(
    int count, {
    Set<int> without = const {},
    num amount = 1,
    int from = 0,
  }) => [
    for (var i = from; i < from + count; i++)
      if (!without.contains(i)) log('${start.addDays(i)}', amount: amount),
  ];

  group('periods (H9)', () {
    test('leave neutral days and today out of both sides', () {
      final today = start.addDays(9);
      // Done 0 to 3, missed 4, excused 5, paused 6 and 7, missed 8, open 9.
      final a = routine(
        [...daily(4), excuse('${start.addDays(5)}')],
        today: today,
        pauses: [Pause(start.addDays(6), start.addDays(7))],
      );
      final all = PeriodSummary.of([a], from: start, to: today);
      expect((all.all.done, all.all.total), (4, 6));
      expect(all.fullDays, 4);
      final before = PeriodSummary.of(
        [a],
        from: start.addDays(-20),
        to: start.addDays(-1),
      );
      expect(before.all.part, isNull);
    });

    test('find the weakest weekday only when days differ', () {
      final today = start.addDays(28);
      // Every Sunday is missed: 2, 9, 16 and 23 days after a Friday.
      final a = routine(daily(28, without: {2, 9, 16, 23}), today: today);
      final some = PeriodSummary.of([a], from: start, to: today);
      expect(some.weakest, DateTime.sunday);
      expect(some.byWeekday[DateTime.sunday].part, 0);
      final b = routine(daily(28), today: today);
      expect(PeriodSummary.of([b], from: start, to: today).weakest, isNull);
    });
  });

  group('insights (H10)', () {
    List<Insight> find(RoutineRecord routine, int days, Day today) =>
        findInsights(
          [routine],
          from: today.addDays(1 - days),
          today: today,
          zone: _Utc(),
        );

    test('name the weekday and the misses behind it', () {
      final today = start.addDays(35);
      final a = routine(
        daily(35, without: {2, 9, 16, 23, 30, 12}),
        today: today,
      );
      final found = find(a, 90, today).single as MissedOn;
      expect(found.pattern.weekday, DateTime.sunday);
      expect((found.pattern.misses, found.pattern.allMisses), (5, 6));
      // Only what lies in the chosen days counts.
      expect(find(a, 7, today), isEmpty);
    });

    test('say nothing in the first four weeks', () {
      final today = start.addDays(27);
      final a = routine(daily(27, without: {2, 9, 16, 23}), today: today);
      expect(find(a, 30, today), isEmpty);
    });

    test('see that an earlier hour goes better', () {
      final today = start.addDays(40);
      LogEntry study(int day, int hour, int minutes) => LogEntry(
        id: 's$day',
        day: start.addDays(day),
        action: LogAction.done,
        amount: minutes.toDouble(),
        doneAt: DateTime.utc(2027, 1, 1 + day, hour),
      );
      final a = routine(
        [
          // 9 of 11 early, 3 of 8 late.
          for (var i = 0; i < 11; i++) study(21 + i, 17, i < 9 ? 30 : 5),
          for (var i = 0; i < 8; i++) study(32 + i, 20, i < 3 ? 30 : 5),
        ],
        today: today,
        kind: TrackingKind.timer,
        target: 30,
      );
      final found = find(a, 20, today).whereType<BetterEarly>().single;
      expect(found.minutes, inInclusiveRange(18 * 60, 20 * 60));
      expect((found.early.done, found.early.total), (9, 11));
      expect((found.late.done, found.late.total), (3, 8));
    });

    test('see a rise, but never a fall', () {
      final today = start.addDays(60);
      List<LogEntry> water(int before, int now) => [
        for (var i = 0; i < 31; i++) log('${start.addDays(i)}', amount: before),
        for (var i = 31; i < 60; i++) log('${start.addDays(i)}', amount: now),
      ];
      RoutineRecord glasses(int before, int now) => routine(
        water(before, now),
        today: today,
        kind: TrackingKind.count,
        target: 8,
      );
      final found = find(glasses(5, 8), 30, today).single as Improving;
      expect((found.before.round(), found.now.round()), (5, 8));
      expect(find(glasses(8, 5), 30, today), isEmpty);
    });
  });

  group('milestones (J3)', () {
    test('are totals and do not mind a break', () {
      final today = start.addDays(69);
      // 45 days, three weeks away, then 5 more.
      final a = routine([...daily(45), ...daily(5, from: 65)], today: today);
      final found = findMilestones([a], today: today);
      expect(found.reached[const Milestone(MilestoneKind.fullDay)], start);
      expect(
        found.reached[const Milestone(MilestoneKind.days, amount: 50)],
        start.addDays(69),
      );
      expect(
        found.reached[const Milestone(MilestoneKind.backAgain)],
        start.addDays(65),
      );
      expect(found.next.first, (
        milestone: const Milestone(MilestoneKind.days, amount: 100),
        have: 50,
      ));
    });

    test('count prayers, hours and updates', () {
      final today = start.addDays(120);
      final found = findMilestones(
        [
          routine(daily(100), today: today, prayer: Prayer.fajr),
          routine(
            daily(40, amount: 30),
            today: today,
            id: 'study',
            kind: TrackingKind.timer,
            target: 30,
          ),
        ],
        today: today,
        updates: [for (var i = 0; i < 12; i++) start.addDays(i)],
      );
      expect(
        found.reached[const Milestone(MilestoneKind.prayers, amount: 100)],
        start.addDays(99),
      );
      expect(
        found.reached[const Milestone(
          MilestoneKind.hours,
          amount: 20,
          routineId: 'study',
        )],
        start.addDays(39),
      );
      expect(
        found.reached[const Milestone(MilestoneKind.updates, amount: 10)],
        start.addDays(9),
      );
    });

    test('can be saved and read back', () {
      for (final milestone in const [
        Milestone(MilestoneKind.fullDay),
        Milestone(MilestoneKind.days, amount: 50),
        Milestone(MilestoneKind.hours, amount: 20, routineId: 'x-1'),
      ]) {
        expect(Milestone.parse(milestone.key), milestone);
      }
      expect(Milestone.parse('from/the/future/9'), isNull);
      expect(Milestone.parse('unknown'), isNull);
    });
  });

  group('the week (J4)', () {
    final today = start.addDays(7);

    test('has one strength and one thing to look at', () {
      final week = WeekRecap.of([
        routine(daily(7), today: today, id: 'steady'),
        routine(
          daily(7, without: {1, 2, 5}),
          today: today,
          id: 'weak',
        ),
        routine(
          daily(7, without: {2}),
          today: today,
          id: 'middle',
        ),
      ], from: start);
      expect((week.all.done, week.all.total), (17, 21));
      expect(week.steady!.id, 'steady');
      expect(week.look!.id, 'weak');
      expect((week.look!.tally.done, week.look!.tally.total), (4, 7));
      expect(week.bestDay, start);
      expect(week.to, start.addDays(6));
    });

    test('finds nothing to improve in a full week', () {
      final week = WeekRecap.of([routine(daily(7), today: today)], from: start);
      expect(week.look, isNull);
      expect(week.days.every((day) => day.isFull), isTrue);
    });

    test('never shows the same routine as both', () {
      final week = WeekRecap.of([
        routine(daily(7, without: {3}), today: today),
      ], from: start);
      expect((week.steady?.id, week.look), ('a', null));
    });

    test('is empty when nothing was logged', () {
      final week = WeekRecap.of([routine([], today: today)], from: start);
      expect((week.steady, week.bestDay), (null, null));
      expect(week.look, isNotNull);
    });
  });
}
