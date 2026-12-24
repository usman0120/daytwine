import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/streaks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// One entry for each day of January 2027 in [days].
List<LogEntry> january(Iterable<int> days) => [
  for (final day in days) log('${Day(2027, 1, day)}'),
];

Iterable<int> range(int first, int last) =>
    Iterable.generate(last - first + 1, (i) => first + i);

Streaks streaks(DayJudge judge, {int firstWeekday = DateTime.monday}) =>
    Streaks.of(
      schedule: judge.schedule,
      resultOn: judge.resultOn,
      today: judge.today,
      firstWeekday: firstWeekday,
    );

void main() {
  group('daily', () {
    test('counts done days in a row, and remembers the best (H3)', () {
      // Done 1 to 7, missed 8, done 9 to 12. Today is the 13th and open.
      final s = streaks(
        judge(january([...range(1, 7), ...range(9, 12)]), today: '2027-01-13'),
      );
      expect((s.current, s.best), (4, 7));
      expect((s.doneRecently, s.dueRecently), (11, 12));
      expect(s.unit, StreakUnit.days);
    });

    test('today counts only once done', () {
      final before = streaks(judge(january([1, 2]), today: '2027-01-03'));
      final after = streaks(judge(january([1, 2, 3]), today: '2027-01-03'));
      expect((before.current, before.dueRecently), (2, 2));
      expect((after.current, after.dueRecently), (3, 3));
    });

    test('neutral days are skipped over (R6, R8)', () {
      // Done 1, 2 and 7. Skipped 3, excused 4, paused 5 and 6.
      final s = streaks(
        judge(
          [
            ...january([1, 2, 7]),
            skip('2027-01-03'),
            excuse('2027-01-04'),
          ],
          today: '2027-01-08',
          pauses: [Pause(d('2027-01-05'), d('2027-01-06'))],
        ),
      );
      expect((s.current, s.best), (3, 3));
      expect((s.doneRecently, s.dueRecently), (3, 3));
    });

    test('a partly done day ends it', () {
      final s = streaks(
        judge(
          [
            log('2027-01-01', amount: 10),
            log('2027-01-02', amount: 9),
            log('2027-01-03', amount: 10),
          ],
          today: '2027-01-04',
          kind: TrackingKind.count,
          versions: [from('2027-01-01', target: 10)],
        ),
      );
      expect((s.current, s.best), (1, 1));
      expect((s.doneRecently, s.dueRecently), (2, 3));
    });

    test('filling in a missed day joins the two runs', () {
      final entries = january([1, 2, 4, 5]);
      expect(streaks(judge(entries, today: '2027-01-06')).current, 2);
      entries.add(log('2027-01-03'));
      expect(streaks(judge(entries, today: '2027-01-06')).current, 5);
    });

    test('consistency looks at exactly 30 days, today included', () {
      // On 31 January the window is 2 to 31 January. Done 1 to 3 only.
      // Today is open, so 29 days are due and 2 are done.
      final s = streaks(judge(january([1, 2, 3]), today: '2027-01-31'));
      expect((s.doneRecently, s.dueRecently), (2, 29));
      expect(s.consistency, closeTo(2 / 29, 1e-9));
    });

    test('there is no percentage before anything was due', () {
      final s = streaks(judge([], today: '2027-01-01'));
      expect(s.consistency, isNull);
      expect((s.current, s.best), (0, 0));
    });

    test('a routine that starts later has no streak yet', () {
      final s = streaks(
        judge([], today: '2027-01-01', versions: [from('2027-02-01')]),
      );
      expect((s.current, s.best, s.dueRecently), (0, 0, 0));
    });

    test('raising the target keeps the streak from before (R9)', () {
      final s = streaks(
        judge(
          [
            for (final day in range(1, 4)) log('2027-01-0$day', amount: 8),
            log('2027-01-05', amount: 10),
          ],
          today: '2027-01-06',
          kind: TrackingKind.count,
          versions: [
            from('2027-01-01', target: 8),
            from('2027-01-05', target: 10),
          ],
        ),
      );
      expect(s.current, 5);
    });
  });

  test('chosen weekdays count only the days that are due', () {
    // Mondays and Thursdays: 4, 7, 11, 14 January. An extra on the 5th.
    final s = streaks(
      judge(
        january([4, 5, 7, 11, 14]),
        today: '2027-01-15',
        versions: [
          from('2027-01-04', repeat: Weekdays(const {1, 4})),
        ],
      ),
    );
    expect((s.current, s.best), (4, 4));
    expect((s.doneRecently, s.dueRecently), (4, 4));
  });

  group('3 times a week', () {
    // Monday to Sunday: 4 to 10, 11 to 17, 18 to 24, 25 to 31 January.
    final versions = [from('2027-01-04', repeat: TimesPerWeek(3))];

    test('counts whole weeks', () {
      final s = streaks(
        judge(
          january([4, 5, 6, 11, 13, 17, 18, 19]),
          today: '2027-01-20',
          versions: versions,
        ),
      );
      expect(s.unit, StreakUnit.weeks);
      expect((s.current, s.best), (2, 2));
      expect((s.doneRecently, s.dueRecently), (2, 2));
    });

    test('this week counts as soon as it is done', () {
      final s = streaks(
        judge(
          january([4, 5, 6, 11, 13, 17, 18, 19, 20]),
          today: '2027-01-20',
          versions: versions,
        ),
      );
      expect((s.current, s.doneRecently, s.dueRecently), (3, 3, 3));
    });

    test('a week that fell short ends it', () {
      final s = streaks(
        judge(
          january([4, 5, 6, 11, 13, 18, 19, 20]),
          today: '2027-01-26',
          versions: versions,
        ),
      );
      expect((s.current, s.best), (1, 1));
      expect((s.doneRecently, s.dueRecently), (2, 3));
    });

    test('more than enough is still one week', () {
      final s = streaks(
        judge(january(range(4, 10)), today: '2027-01-11', versions: versions),
      );
      expect((s.current, s.best), (1, 1));
    });

    test('an excused day covers one of the times', () {
      Streaks withDone(List<int> days) => streaks(
        judge(
          [
            ...january([4, 5, 6, ...days]),
            excuse('2027-01-13'),
          ],
          today: '2027-01-18',
          versions: versions,
        ),
      );
      // 2 done and 1 excused: the week is neutral and the streak is safe.
      expect(withDone([11, 12]).current, 1);
      expect(withDone([11, 12]).dueRecently, 1);
      // 1 done and 1 excused is still one short.
      expect(withDone([11]).current, 0);
    });

    test('a paused week is neutral', () {
      final s = streaks(
        judge(
          january([4, 5, 6, 18, 19, 20]),
          today: '2027-01-25',
          versions: versions,
          pauses: [Pause(d('2027-01-11'), d('2027-01-17'))],
        ),
      );
      expect((s.current, s.best, s.dueRecently), (2, 2, 2));
    });

    test('starting late in a week does not lose that week', () {
      // Starts on Friday 8 January.
      final s = streaks(
        judge(
          january([8, 11, 12, 13]),
          today: '2027-01-18',
          versions: [from('2027-01-08', repeat: TimesPerWeek(3))],
        ),
      );
      expect((s.current, s.dueRecently), (1, 1));
    });

    test('the first day of the week follows the setting', () {
      // Saturday 9 to Friday 15 January is one week, starting Saturday.
      final j = judge(
        january([9, 10, 15]),
        today: '2027-01-16',
        versions: versions,
      );
      expect(streaks(j, firstWeekday: DateTime.saturday).current, 1);
      expect(streaks(j).best, 0);
    });

    test('a week with two targets is judged by the easier one', () {
      for (final (first, second) in [(3, 5), (5, 3)]) {
        final s = streaks(
          judge(
            january([11, 12, 13]),
            today: '2027-01-18',
            versions: [
              from('2027-01-11', repeat: TimesPerWeek(first)),
              from('2027-01-14', repeat: TimesPerWeek(second)),
            ],
          ),
        );
        expect(s.current, 1, reason: '$first then $second');
      }
    });

    test('days a helper has not received yet do not end it', () {
      final s = streaks(
        judge(
          january([4, 5, 6, 11]),
          today: '2027-01-20',
          versions: versions,
          knownBefore: d('2027-01-12'),
        ),
      );
      expect((s.current, s.dueRecently), (1, 1));
    });
  });

  test('changing from daily to weekly starts a new count', () {
    // Days and weeks cannot be added together.
    final s = streaks(
      judge(
        january([...range(1, 10), 11, 12, 13]),
        today: '2027-01-18',
        versions: [
          from('2027-01-01'),
          from('2027-01-11', repeat: TimesPerWeek(3)),
        ],
      ),
    );
    expect((s.unit, s.current, s.best), (StreakUnit.weeks, 1, 1));
  });

  test('a planned change does not affect the streak before it starts', () {
    final s = streaks(
      judge(
        january([1, 2, 3]),
        today: '2027-01-04',
        versions: [
          from('2027-01-01'),
          from('2027-02-01', repeat: TimesPerWeek(3)),
        ],
      ),
    );
    expect((s.unit, s.current), (StreakUnit.days, 3));
  });
}
