import 'dart:math';

import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  DayStatus statusOf(DayJudge judge, String day) =>
      judge.resultOn(d(day)).status;

  group('a tick routine', () {
    final j = judge([log('2027-01-02')], today: '2027-01-05');

    test('is done, missed, open or not due', () {
      expect(statusOf(j, '2026-12-31'), DayStatus.notDue);
      expect(statusOf(j, '2027-01-02'), DayStatus.done);
      expect(statusOf(j, '2027-01-03'), DayStatus.missed);
      expect(statusOf(j, '2027-01-05'), DayStatus.open);
      expect(statusOf(j, '2027-01-06'), DayStatus.open);
    });

    test('ticked on two phones counts once', () {
      final twice = judge([
        log('2027-01-02'),
        log('2027-01-02'),
      ], today: '2027-01-05');
      expect(twice.resultOn(d('2027-01-02')).amount, 1);
    });
  });

  group('amounts (R2)', () {
    final versions = [from('2027-01-01', target: 10)];

    test('6 of 10 is open today and partly done once the day closes', () {
      final entries = [
        log('2027-01-02', amount: 4),
        log('2027-01-02', amount: 2),
      ];
      DayResult on(String today) => judge(
        entries,
        today: today,
        kind: TrackingKind.count,
        versions: versions,
      ).resultOn(d('2027-01-02'));

      expect(on('2027-01-02').status, DayStatus.open);
      expect(on('2027-01-03').status, DayStatus.partlyDone);
      expect(on('2027-01-03').amount, 6);
      expect(on('2027-01-03').target, 10);
    });

    test('both phones count, but one entry received twice counts once', () {
      final same = log('2027-01-02', amount: 4, id: 'same');
      final j = judge(
        [same, same, log('2027-01-02', amount: 5)],
        today: '2027-01-05',
        kind: TrackingKind.count,
        versions: versions,
      );
      expect(j.resultOn(d('2027-01-02')).amount, 9);
    });

    test('ten times 0.1 reaches 1', () {
      final j = judge(
        [for (var i = 0; i < 10; i++) log('2027-01-02', amount: 0.1)],
        today: '2027-01-05',
        kind: TrackingKind.timer,
      );
      expect(statusOf(j, '2027-01-02'), DayStatus.done);
    });

    test('a broken amount adds nothing', () {
      final j = judge(
        [
          log('2027-01-02', amount: -5),
          log('2027-01-02', amount: double.nan),
          log('2027-01-02', amount: double.infinity),
        ],
        today: '2027-01-05',
        kind: TrackingKind.count,
      );
      expect(statusOf(j, '2027-01-02'), DayStatus.missed);
    });
  });

  group('clock time: in bed by 11 PM', () {
    DayStatus at(List<int> minutes) => statusOf(
      judge(
        [for (final m in minutes) log('2027-01-02', amount: m)],
        today: '2027-01-05',
        kind: TrackingKind.clock,
        versions: [from('2027-01-01', target: 23 * 60)],
      ),
      '2027-01-02',
    );

    test('at the time or earlier is done', () {
      expect(at([23 * 60]), DayStatus.done);
      expect(at([22 * 60]), DayStatus.done);
      expect(at([0]), DayStatus.done);
    });

    test('later is partly done, also after midnight', () {
      expect(at([23 * 60 + 1]), DayStatus.partlyDone);
      expect(at([24 * 60 + 30]), DayStatus.partlyDone);
    });

    test('the earliest log counts', () {
      expect(at([24 * 60, 22 * 60]), DayStatus.done);
    });
  });

  group('steps', () {
    final versions = [
      from('2027-01-01', steps: ['wash', 'dress']),
      from('2027-01-10', steps: ['wash', 'dress', 'eat']),
    ];
    DayStatus after(String day, List<String> steps) => statusOf(
      judge(
        [for (final s in steps) log(day, step: s)],
        today: '2027-02-01',
        kind: TrackingKind.steps,
        versions: versions,
      ),
      day,
    );

    test('every step needs a log, and a repeated step counts once', () {
      expect(after('2027-01-02', ['wash', 'dress']), DayStatus.done);
      expect(after('2027-01-02', ['wash', 'wash']), DayStatus.partlyDone);
      expect(after('2027-01-02', ['wash', 'other']), DayStatus.partlyDone);
    });

    test('a step added later does not change the past (R9)', () {
      expect(after('2027-01-09', ['wash', 'dress']), DayStatus.done);
      expect(after('2027-01-10', ['wash', 'dress']), DayStatus.partlyDone);
    });
  });

  test('any rating is done, even the lowest', () {
    final j = judge(
      [log('2027-01-02')],
      today: '2027-01-05',
      kind: TrackingKind.rating,
      versions: [from('2027-01-01', target: 5)],
    );
    expect(statusOf(j, '2027-01-02'), DayStatus.done);
  });

  group('undo, skip and excuse (R6)', () {
    test('undo removes only the entry it names', () {
      final first = log('2027-01-02', amount: 6);
      final second = log('2027-01-02', amount: 4);
      final j = judge(
        [undo(second), first, second],
        today: '2027-01-05',
        kind: TrackingKind.count,
        versions: [from('2027-01-01', target: 10)],
      );
      expect(j.resultOn(d('2027-01-02')).amount, 6);
    });

    test('undoing an excuse makes the day missed again', () {
      final excused = excuse('2027-01-02');
      expect(
        statusOf(judge([excused], today: '2027-01-05'), '2027-01-02'),
        DayStatus.excused,
      );
      expect(
        statusOf(
          judge([excused, undo(excused)], today: '2027-01-05'),
          '2027-01-02',
        ),
        DayStatus.missed,
      );
    });

    test('an undo cannot be undone: doing it again is a new entry', () {
      final done = log('2027-01-02');
      final undone = undo(done);
      final entries = [done, undone, undo(undone)];
      expect(
        statusOf(judge(entries, today: '2027-01-05'), '2027-01-02'),
        DayStatus.missed,
      );
      expect(
        statusOf(
          judge([...entries, log('2027-01-02')], today: '2027-01-05'),
          '2027-01-02',
        ),
        DayStatus.done,
      );
    });

    test('skipped and excused are neutral, also today', () {
      final j = judge([
        skip('2027-01-02'),
        excuse('2027-01-05'),
      ], today: '2027-01-05');
      expect(statusOf(j, '2027-01-02'), DayStatus.skipped);
      expect(statusOf(j, '2027-01-05'), DayStatus.excused);
      expect(DayStatus.skipped.isNeutral, isTrue);
      expect(DayStatus.excused.isNeutral, isTrue);
    });

    test('reaching the target beats an excuse, part of it does not', () {
      DayStatus withAmount(int amount) => statusOf(
        judge(
          [excuse('2027-01-02'), log('2027-01-02', amount: amount)],
          today: '2027-01-05',
          kind: TrackingKind.count,
          versions: [from('2027-01-01', target: 10)],
        ),
        '2027-01-02',
      );
      expect(withAmount(10), DayStatus.done);
      expect(withAmount(3), DayStatus.excused);
    });

    test('a parent confirming a step changes nothing in the result', () {
      final j = judge([
        log('2027-01-02', action: LogAction.confirm),
      ], today: '2027-01-05');
      expect(statusOf(j, '2027-01-02'), DayStatus.missed);
    });
  });

  group('several times a day', () {
    final versions = [from('2027-01-01', slots: 3)];
    DayResult on(List<LogEntry> entries, {String today = '2027-01-05'}) =>
        judge(
          entries,
          today: today,
          versions: versions,
        ).resultOn(d('2027-01-02'));

    test('the day is done when every time is done', () {
      final all = [for (var s = 0; s < 3; s++) log('2027-01-02', slot: s)];
      expect(on(all).status, DayStatus.done);
      expect(on(all.take(2).toList()).status, DayStatus.partlyDone);
      expect(
        on(all.take(2).toList(), today: '2027-01-02').status,
        DayStatus.open,
      );
      expect(on([]).status, DayStatus.missed);
    });

    test('an excused time is left out of the day', () {
      final result = on([
        log('2027-01-02'),
        log('2027-01-02', slot: 1),
        excuse('2027-01-02', slot: 2),
      ]);
      expect(result.status, DayStatus.done);
      expect(result.amount, 2);
      expect(result.target, 2);
    });

    test('excused only when every time is', () {
      expect(on([excuse('2027-01-02')]).status, DayStatus.missed);
      expect(
        on([
          skip('2027-01-02'),
          excuse('2027-01-02', slot: 1),
          skip('2027-01-02', slot: 2),
        ]).status,
        DayStatus.excused,
      );
    });

    test('each time has its own result', () {
      final result = on([log('2027-01-02'), excuse('2027-01-02', slot: 1)]);
      expect(
        [for (final s in result.slots) s.status],
        [DayStatus.done, DayStatus.excused, DayStatus.missed],
      );
    });

    test('a time that no longer exists is ignored', () {
      expect(on([log('2027-01-02', slot: 7)]).status, DayStatus.missed);
    });
  });

  group('pauses (R8)', () {
    test('both ends are included, and paused is never missed', () {
      final j = judge(
        [],
        today: '2027-01-20',
        pauses: [Pause(d('2027-01-05'), d('2027-01-07'))],
      );
      expect(statusOf(j, '2027-01-04'), DayStatus.missed);
      expect(statusOf(j, '2027-01-05'), DayStatus.paused);
      expect(statusOf(j, '2027-01-07'), DayStatus.paused);
      expect(statusOf(j, '2027-01-08'), DayStatus.missed);
      expect(DayStatus.paused.isNeutral, isTrue);
    });

    test('a pause with no end covers today and later', () {
      final j = judge(
        [],
        today: '2027-01-20',
        pauses: [Pause(d('2027-01-05'), null)],
      );
      expect(statusOf(j, '2027-01-20'), DayStatus.paused);
      expect(statusOf(j, '2028-01-20'), DayStatus.paused);
    });

    test('something done while paused still shows as done', () {
      final j = judge(
        [log('2027-01-06')],
        today: '2027-01-20',
        pauses: [Pause(d('2027-01-05'), d('2027-01-07'))],
      );
      expect(statusOf(j, '2027-01-06'), DayStatus.done);
    });

    test('a pause cannot end before it starts', () {
      expect(
        () => Pause(d('2027-01-05'), d('2027-01-04')),
        throwsArgumentError,
      );
    });
  });

  group('days that close late or never happen', () {
    test('Isha stays open after midnight until its window ends', () {
      final j = judge([], today: '2027-01-06', openFrom: d('2027-01-05'));
      expect(statusOf(j, '2027-01-05'), DayStatus.open);
      expect(statusOf(j, '2027-01-04'), DayStatus.missed);
    });

    test('a date skipped by crossing the date line is neutral', () {
      final j = judge(
        [],
        today: '2027-01-20',
        datesNeverLived: {d('2027-01-10')},
      );
      expect(statusOf(j, '2027-01-10'), DayStatus.notDue);
      expect(statusOf(j, '2027-01-11'), DayStatus.missed);
    });

    test('a helper sees unknown, not missed, after the last sync', () {
      final j = judge(
        [log('2027-01-04')],
        today: '2027-01-06',
        knownBefore: d('2027-01-03'),
      );
      expect(statusOf(j, '2027-01-02'), DayStatus.missed);
      expect(statusOf(j, '2027-01-03'), DayStatus.unknown);
      expect(statusOf(j, '2027-01-04'), DayStatus.done);
      expect(statusOf(j, '2027-01-06'), DayStatus.open);
    });
  });

  test('N times a week never misses a single day', () {
    final j = judge(
      [log('2027-01-05')],
      today: '2027-01-20',
      versions: [from('2027-01-01', repeat: TimesPerWeek(3))],
    );
    expect(statusOf(j, '2027-01-05'), DayStatus.done);
    expect(statusOf(j, '2027-01-06'), DayStatus.free);
    expect(DayStatus.free.isNeutral, isTrue);
  });

  test('the order entries arrive in never changes a result', () {
    final wrong = log('2027-01-02', amount: 9);
    final entries = [
      log('2027-01-02', amount: 4),
      wrong,
      undo(wrong),
      log('2027-01-03', amount: 10),
      excuse('2027-01-04'),
      log('2027-01-04', amount: 2),
    ];
    final random = Random(1);
    for (var i = 0; i < 50; i++) {
      final j = judge(
        [...entries]..shuffle(random),
        today: '2027-01-20',
        kind: TrackingKind.count,
        versions: [from('2027-01-01', target: 10)],
      );
      expect(statusOf(j, '2027-01-02'), DayStatus.partlyDone);
      expect(j.resultOn(d('2027-01-02')).amount, 4);
      expect(statusOf(j, '2027-01-03'), DayStatus.done);
      expect(statusOf(j, '2027-01-04'), DayStatus.excused);
    }
  });
}
