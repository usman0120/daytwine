import 'package:daytwine/domain/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads and writes YYYY-MM-DD', () {
    expect(Day.parse('2027-01-05'), Day(2027, 1, 5));
    expect(Day(2027, 1, 5).toString(), '2027-01-05');
  });

  test('refuses text that is not a real date', () {
    for (final bad in ['2027-02-29', '2027-13-01', '2027-1-5', 'today', '']) {
      expect(() => Day.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('refuses numbers that are not a real date', () {
    expect(() => Day(2027, 2, 29), throwsArgumentError);
    expect(() => Day(2027, 4, 31), throwsArgumentError);
  });

  test('adds days over month, year and leap day', () {
    expect(Day(2027, 12, 31).addDays(1), Day(2028, 1, 1));
    expect(Day(2028, 2, 28).addDays(1), Day(2028, 2, 29));
    expect(Day(2027, 3, 1).addDays(-1), Day(2027, 2, 28));
  });

  test('counts days across clock changes', () {
    // Clocks change on 28 March and 31 October 2027 in Europe.
    expect(Day(2027, 3, 29).daysSince(Day(2027, 3, 27)), 2);
    expect(Day(2027, 11, 1).daysSince(Day(2027, 10, 30)), 2);
  });

  test('knows its weekday and order', () {
    expect(Day(2027, 1, 26).weekday, DateTime.tuesday);
    expect(Day(2027, 1, 26) > Day(2027, 1, 25), isTrue);
    expect(Day(2027, 1, 26) <= Day(2027, 1, 26), isTrue);
  });

  test('finds the start of the week for any first weekday', () {
    final tuesday = Day(2027, 1, 26);
    expect(tuesday.weekStart(DateTime.monday), Day(2027, 1, 25));
    expect(tuesday.weekStart(DateTime.sunday), Day(2027, 1, 24));
    expect(tuesday.weekStart(DateTime.saturday), Day(2027, 1, 23));
    expect(tuesday.weekStart(DateTime.tuesday), tuesday);
  });

  test('knows month lengths', () {
    expect(Day.daysInMonth(2027, 2), 28);
    expect(Day.daysInMonth(2028, 2), 29);
    expect(Day.daysInMonth(2100, 2), 28);
    expect(Day.daysInMonth(2027, 12), 31);
  });
}
