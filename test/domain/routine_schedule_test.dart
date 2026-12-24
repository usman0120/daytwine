import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  RoutineSchedule water(List<RoutineVersion> versions) =>
      RoutineSchedule(TrackingKind.count, versions);

  test('changing 8 to 10 leaves old days judged against 8 (R9)', () {
    final schedule = water([from('2027-01-01', target: 8)])
        .edited(from('2027-01-05', target: 10), today: d('2027-01-05'));
    final j = DayJudge(
      schedule: schedule,
      entries: [log('2027-01-04', amount: 8), log('2027-01-05', amount: 8)],
      today: d('2027-01-06'),
    );
    expect(j.resultOn(d('2027-01-04')).status, DayStatus.done);
    expect(j.resultOn(d('2027-01-04')).target, 8);
    expect(j.resultOn(d('2027-01-05')).status, DayStatus.partlyDone);
    expect(j.resultOn(d('2027-01-05')).target, 10);
  });

  test('a second edit on the same day replaces the first', () {
    final schedule = water([from('2027-01-01', target: 8)])
        .edited(from('2027-01-05', target: 10), today: d('2027-01-05'))
        .edited(from('2027-01-05', target: 12), today: d('2027-01-05'));
    expect([for (final v in schedule.versions) v.target], [8, 12]);
  });

  test('an edit replaces a change that was planned for later', () {
    final schedule = water([
      from('2027-01-01', target: 8),
      from('2027-02-01', target: 20),
    ]).edited(from('2027-01-05', target: 10), today: d('2027-01-05'));
    expect(schedule.versionOn(d('2027-02-02'))!.target, 10);
  });

  test('the past cannot be edited', () {
    expect(
      () =>
          water([from('2027-01-01')])
              .edited(from('2027-01-04'), today: d('2027-01-05')),
      throwsArgumentError,
    );
  });

  test('a routine ends on its last day, included', () {
    final schedule = water([from('2027-01-01', until: '2027-01-31')]);
    expect(schedule.isDue(d('2027-01-31')), isTrue);
    expect(schedule.isDue(d('2027-02-01')), isFalse);
  });

  test('a new version ends the one before it', () {
    final schedule = water([
      from('2027-01-01', repeat: Weekdays(const {1})),
      from('2027-01-10', repeat: Weekdays(const {2})),
    ]);
    // 11 January 2027 is a Monday.
    expect(schedule.isDue(d('2027-01-04')), isTrue);
    expect(schedule.isDue(d('2027-01-11')), isFalse);
    expect(schedule.isDue(d('2027-01-12')), isTrue);
  });

  group('every 3 days', () {
    final start = from('2027-01-01', repeat: EveryNDays(3), target: 8);

    test('keeps its rhythm when only the target changes', () {
      // Due on 1, 4, 7 and 10 January. The edit is on the 5th.
      final schedule = water([start]).edited(
        from('2027-01-05', repeat: EveryNDays(3), target: 10),
        today: d('2027-01-05'),
      );
      expect(schedule.isDue(d('2027-01-05')), isFalse);
      expect(schedule.isDue(d('2027-01-07')), isTrue);
      expect(schedule.isDue(d('2027-01-10')), isTrue);
    });

    test('starts a new rhythm when the repeat changes', () {
      final schedule = water([start]).edited(
        from('2027-01-05', repeat: EveryNDays(2)),
        today: d('2027-01-05'),
      );
      expect(schedule.isDue(d('2027-01-05')), isTrue);
      expect(schedule.isDue(d('2027-01-07')), isTrue);
      expect(schedule.isDue(d('2027-01-08')), isFalse);
    });

    test('starts a new rhythm after a break', () {
      final schedule = water([
        from('2027-01-01', until: '2027-01-10', repeat: EveryNDays(3)),
        from('2027-01-20', repeat: EveryNDays(3)),
      ]);
      expect(schedule.isDue(d('2027-01-15')), isFalse);
      expect(schedule.isDue(d('2027-01-20')), isTrue);
    });
  });

  test('impossible versions are refused', () {
    expect(() => from('2027-01-02', until: '2027-01-01'), throwsArgumentError);
    expect(() => from('2027-01-01', target: 0), throwsArgumentError);
    expect(() => from('2027-01-01', target: double.nan), throwsArgumentError);
    expect(() => from('2027-01-01', slots: 0), throwsArgumentError);
    expect(() => water([]), throwsArgumentError);
    expect(
      () => water([from('2027-01-01'), from('2027-01-01')]),
      throwsArgumentError,
    );
    expect(
      () => RoutineSchedule(TrackingKind.steps, [from('2027-01-01')]),
      throwsArgumentError,
    );
    expect(
      () => RoutineSchedule(TrackingKind.clock, [from('2027-01-01', slots: 2)]),
      throwsArgumentError,
    );
  });
}
