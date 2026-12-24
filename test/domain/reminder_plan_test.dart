import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/reminder_plan.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

class _Riyadh implements ZoneRules {
  const _Riyadh();

  @override
  Duration offsetAt(DateTime utc) => const Duration(hours: 3);
}

/// Germany on 28 March 2027, when 2 AM becomes 3 AM.
class _Berlin implements ZoneRules {
  const _Berlin();

  @override
  Duration offsetAt(DateTime utc) =>
      Duration(hours: utc.isBefore(DateTime.utc(2027, 3, 28, 1)) ? 1 : 2);
}

void main() {
  // A Tuesday, 4:20 PM in Riyadh.
  final today = d('2027-01-26');
  final now = DateTime.utc(2027, 1, 26, 13, 20);

  RemindedRoutine routine(
    String id,
    List<SlotTime> slots, {
    List<ReminderRule>? rules,
    RepeatRule repeat = const Daily(),
    List<LogEntry> logs = const [],
    Day? asOf,
  }) => (
    id: id,
    judge: DayJudge(
      schedule: RoutineSchedule(TrackingKind.tick, [
        RoutineVersion(from: d('2027-01-01'), repeat: repeat, slots: slots),
      ]),
      entries: logs,
      today: asOf ?? today,
    ),
    rules:
        rules ?? [for (var i = 0; i < slots.length; i++) ReminderRule(slot: i)],
  );

  List<PlannedReminder> plan(
    List<RemindedRoutine> routines, {
    DateTime? at,
    Day? on,
    ZoneRules zone = const _Riyadh(),
    QuietHours? quiet,
    int? finishAt,
    bool finished = false,
    bool grouped = true,
    int limit = 200,
  }) => planReminders(
    routines: routines,
    now: at ?? now,
    today: on ?? today,
    zone: zone,
    firstWeekday: DateTime.sunday,
    quiet: quiet,
    finishAt: finishAt,
    finishedToday: finished,
    grouped: grouped,
    limit: limit,
  );

  group('which moments', () {
    test('the next seven days, without what has passed', () {
      final passed = plan([
        routine('a', [ExactTime(16 * 60)]),
      ]);
      expect(passed.map((p) => '${p.day}'), [
        for (var i = 27; i <= 31; i++) '2027-01-$i',
        '2027-02-01',
      ]);
      final later = plan([
        routine('a', [ExactTime(20 * 60)]),
      ]);
      expect(later, hasLength(7));
      expect(later.first.at, DateTime.utc(2027, 1, 26, 17));
    });

    test('before or after its time', () {
      final early = plan([
        routine(
          'a',
          [ExactTime(20 * 60)],
          rules: const [ReminderRule(slot: 0, offset: -30)],
        ),
      ]);
      expect(early.first.at, DateTime.utc(2027, 1, 26, 16, 30));
    });

    test('a changed clock keeps 8 AM at 8 AM', () {
      final plans = plan(
        [
          routine('a', [ExactTime(8 * 60)], asOf: d('2027-03-27')),
        ],
        at: DateTime.utc(2027, 3, 27),
        on: d('2027-03-27'),
        zone: const _Berlin(),
      );
      expect(plans[0].at, DateTime.utc(2027, 3, 27, 7));
      expect(plans[1].at, DateTime.utc(2027, 3, 28, 6));
    });

    test('at most 200, the earliest first', () {
      final plans = plan([
        for (var i = 0; i < 10; i++)
          routine('r$i', [for (var h = 0; h < 8; h++) ExactTime(h * 120 + i)]),
      ]);
      expect(plans, hasLength(200));
      expect([
        for (final p in plans) p.at,
      ], [for (final p in plans) p.at]..sort());
    });

    test('a part of the day may come late, a chosen time may not', () {
      final both = plan([
        routine('a', [const PartOfDay(DayPart.evening)]),
        routine('b', [ExactTime(20 * 60)]),
      ]);
      expect(both.first.isExact, isFalse);
      expect(both[1].isExact, isTrue);
    });
  });

  group('nothing to remind of', () {
    test('done, skipped, excused', () {
      for (final entry in [
        log('2027-01-26'),
        skip('2027-01-26'),
        excuse('2027-01-26'),
      ]) {
        final plans = plan([
          routine('a', [ExactTime(20 * 60)], logs: [entry]),
        ]);
        expect(plans.first.day, d('2027-01-27'));
      }
    });

    test('only the time that was done', () {
      final plans = plan([
        routine(
          'a',
          [ExactTime(18 * 60), ExactTime(20 * 60)],
          logs: [log('2027-01-26')],
        ),
      ]);
      expect(plans.first.slots.single.slot, 1);
    });

    test('a day that is free', () {
      final plans = plan([
        routine('a', [
          ExactTime(20 * 60),
        ], repeat: Weekdays(const {DateTime.friday})),
      ]);
      expect(plans.map((p) => p.day), [d('2027-01-29')]);
    });

    test('three times a week, after three', () {
      final plans = plan([
        routine(
          'a',
          [ExactTime(20 * 60)],
          repeat: TimesPerWeek(2),
          logs: [log('2027-01-24'), log('2027-01-25')],
        ),
      ]);
      // The next week starts on Sunday.
      expect(plans.first.day, d('2027-01-31'));
    });
  });

  group('quiet hours', () {
    const night = (from: 23 * 60, to: 5 * 60);

    test('run past midnight', () {
      expect(isQuiet(night, 23 * 60), isTrue);
      expect(isQuiet(night, 0), isTrue);
      expect(isQuiet(night, 5 * 60), isFalse);
      expect(isQuiet(night, 22 * 60 + 59), isFalse);
      expect(isQuiet((from: 13 * 60, to: 15 * 60), 14 * 60), isTrue);
      expect(isQuiet((from: 60, to: 60), 60), isFalse);
      expect(isQuiet(null, 0), isFalse);
    });

    test('are silent, except for what is important', () {
      final plans = plan([
        routine('a', [ExactTime(23 * 60 + 30)]),
        routine(
          'b',
          [ExactTime(23 * 60 + 30)],
          rules: const [ReminderRule(slot: 0, isImportant: true)],
        ),
        routine('c', [ExactTime(22 * 60)]),
      ], quiet: night);
      bool silent(String id) =>
          plans.firstWhere((p) => p.slots.single.routineId == id).isSilent;
      expect(silent('a'), isTrue);
      expect(silent('b'), isFalse);
      expect(silent('c'), isFalse);
    });
  });

  group('several at once', () {
    RemindedRoutine at8(String id) => routine(id, [ExactTime(20 * 60)]);

    test('three become one', () {
      final plans = plan([at8('a'), at8('b'), at8('c')]);
      expect(plans, hasLength(7));
      expect(plans.first.slots.map((s) => s.routineId), ['a', 'b', 'c']);
    });

    test('two stay two, and so do three when it is off', () {
      expect(plan([at8('a'), at8('b')]), hasLength(14));
      expect(
        plan([at8('a'), at8('b'), at8('c')], grouped: false),
        hasLength(21),
      );
    });
  });

  group('finish my day', () {
    test('comes each evening until it is done', () {
      expect(plan([], finishAt: 21 * 60), hasLength(7));
      expect(
        plan([], finishAt: 21 * 60, finished: true).first.day,
        d('2027-01-27'),
      );
      expect(plan([]), isEmpty);
    });

    test('is never put into a group', () {
      final plans = plan([
        for (final id in ['a', 'b', 'c']) routine(id, [ExactTime(21 * 60)]),
      ], finishAt: 21 * 60);
      expect(plans, hasLength(14));
      expect(plans.where((p) => p.isFinish), hasLength(7));
    });
  });

  group('the reminder of a draft', () {
    final draft = RoutineDraft(
      start: today,
      name: 'Walk',
      slots: [ExactTime(18 * 60)],
    );

    test('is never there by itself', () {
      expect(draft.reminder, isNull);
      expect(draft.copyWith(slots: [ExactTime(60)]).reminder, isNull);
    });

    test('follows the time', () {
      final reminded = draft.copyWith(
        reminder: () =>
            const DraftReminder(minutes: 17 * 60 + 30, isImportant: true),
      );
      expect(reminded.copyWith(name: 'Run').reminder?.minutes, 17 * 60 + 30);
      expect(
        reminded.copyWith(slots: [ExactTime(19 * 60)]).reminder,
        const DraftReminder(minutes: 18 * 60 + 30, isImportant: true),
      );
      expect(
        reminded
            .copyWith(slots: [ExactTime(60), ExactTime(120)])
            .reminder
            ?.minutes,
        isNull,
      );
      expect(
        reminded.copyWith(slots: [const AnyTime()]).reminder?.minutes,
        14 * 60,
      );
    });

    test('of a clock time comes half an hour before', () {
      expect(
        draft.withKind(TrackingKind.clock).usualReminderMinutes,
        22 * 60 + 30,
      );
    });

    test('can be taken away', () {
      final reminded = draft.copyWith(
        reminder: () => const DraftReminder(minutes: 60),
      );
      expect(reminded.copyWith(reminder: () => null).reminder, isNull);
    });
  });
}
