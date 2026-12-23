import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(String text) => Day.parse(text);

/// Every due day from [from] to [to], as text.
List<String> due(RepeatRule rule, String start, String from, String to) => [
  for (var day = d(from); day <= d(to); day = day.addDays(1))
    if (rule.isDue(day, start: d(start))) '$day',
];

void main() {
  test('nothing is due before the start day', () {
    for (final rule in <RepeatRule>[
      const Daily(),
      Weekdays(const {1, 2, 3, 4, 5, 6, 7}),
      TimesPerWeek(3),
      EveryNDays(1),
      Monthly(1),
      Yearly(1, 1),
      Once(d('2027-01-01')),
    ]) {
      expect(rule.isDue(d('2027-01-01'), start: d('2027-01-02')), isFalse);
    }
  });

  test('daily is due every day, leap day included', () {
    expect(due(const Daily(), '2028-02-28', '2028-02-27', '2028-03-01'), [
      '2028-02-28',
      '2028-02-29',
      '2028-03-01',
    ]);
  });

  test('weekdays are due only on the chosen days', () {
    final rule = Weekdays(const {DateTime.monday, DateTime.friday});
    expect(due(rule, '2027-01-01', '2027-01-01', '2027-01-12'), [
      '2027-01-01',
      '2027-01-04',
      '2027-01-08',
      '2027-01-11',
    ]);
  });

  test('N times a week can be done on any day', () {
    final rule = TimesPerWeek(3);
    expect(due(rule, '2027-01-04', '2027-01-04', '2027-01-10'), hasLength(7));
    expect(rule.isJudgedByWeek, isTrue);
    expect(const Daily().isJudgedByWeek, isFalse);
  });

  group('every N days', () {
    test('counts from the start over month ends and leap day', () {
      expect(due(EveryNDays(3), '2028-02-25', '2028-02-25', '2028-03-08'), [
        '2028-02-25',
        '2028-02-28',
        '2028-03-02',
        '2028-03-05',
        '2028-03-08',
      ]);
    });

    test('keeps its rhythm through both clock changes', () {
      final days = due(EveryNDays(2), '2027-03-01', '2027-03-01', '2027-11-30');
      for (var i = 1; i < days.length; i++) {
        expect(d(days[i]).daysSince(d(days[i - 1])), 2);
      }
    });
  });

  group('monthly', () {
    test('the 31st moves to the last day of shorter months', () {
      expect(due(Monthly(31), '2027-01-01', '2027-01-01', '2027-06-30'), [
        '2027-01-31',
        '2027-02-28',
        '2027-03-31',
        '2027-04-30',
        '2027-05-31',
        '2027-06-30',
      ]);
    });

    test('the 30th uses 29 February in a leap year', () {
      expect(due(Monthly(30), '2028-02-01', '2028-02-01', '2028-03-31'), [
        '2028-02-29',
        '2028-03-30',
      ]);
    });
  });

  group('yearly', () {
    test('29 February becomes 28 February in other years', () {
      expect(due(Yearly(2, 29), '2028-01-01', '2028-01-01', '2032-12-31'), [
        '2028-02-29',
        '2029-02-28',
        '2030-02-28',
        '2031-02-28',
        '2032-02-29',
      ]);
    });

    test('a normal date comes once a year', () {
      expect(due(Yearly(12, 31), '2027-01-01', '2027-01-01', '2028-12-31'), [
        '2027-12-31',
        '2028-12-31',
      ]);
    });
  });

  test('once is due on its own day only', () {
    final rule = Once(d('2027-01-29'));
    expect(due(rule, '2027-01-01', '2027-01-01', '2028-02-01'), ['2027-01-29']);
  });

  test('nonsense is refused', () {
    expect(() => Weekdays(const {}), throwsArgumentError);
    expect(() => Weekdays(const {0}), throwsArgumentError);
    expect(() => Weekdays(const {8}), throwsArgumentError);
    expect(() => TimesPerWeek(0), throwsArgumentError);
    expect(() => TimesPerWeek(8), throwsArgumentError);
    expect(() => EveryNDays(0), throwsArgumentError);
    expect(() => Monthly(0), throwsArgumentError);
    expect(() => Monthly(32), throwsArgumentError);
    expect(() => Yearly(2, 30), throwsArgumentError);
    expect(() => Yearly(13, 1), throwsArgumentError);
  });

  test('every rule survives saving and loading', () {
    final rules = <String, RepeatRule>{
      'daily': const Daily(),
      'weekdays:1,5': Weekdays(const {5, 1}),
      'week:3': TimesPerWeek(3),
      'every:2': EveryNDays(2),
      'monthly:31': Monthly(31),
      'yearly:02-29': Yearly(2, 29),
      'once:2027-01-29': Once(d('2027-01-29')),
    };
    for (final MapEntry(key: text, value: rule) in rules.entries) {
      expect(rule.encode(), text);
      expect(RepeatRule.decode(text), rule);
      expect(RepeatRule.decode(text).hashCode, rule.hashCode);
    }
  });

  test('damaged text is refused, not guessed', () {
    for (final bad in [
      '',
      'hourly',
      'daily:1',
      'every',
      'every:x',
      'every:0',
      'weekdays:',
      'weekdays:9',
      'yearly:2',
      'once:2027-02-30',
    ]) {
      expect(() => RepeatRule.decode(bad), throwsFormatException, reason: bad);
    }
  });
}
