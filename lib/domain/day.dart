import 'package:meta/meta.dart';

/// A calendar date with no time or zone, saved as `YYYY-MM-DD`.
///
/// It counts in UTC inside, so clock changes can never move or skip a day.
@immutable
class Day implements Comparable<Day> {
  factory Day(int year, int month, int day) {
    if (!_exists(year, month, day)) {
      throw ArgumentError('Not a real date: $year-$month-$day');
    }
    return Day._(DateTime.utc(year, month, day));
  }

  /// Reads `YYYY-MM-DD`. Throws a [FormatException] for anything else.
  factory Day.parse(String text) {
    final parts = _pattern.firstMatch(text);
    if (parts == null) throw FormatException('Not a date', text);
    final year = int.parse(parts[1]!);
    final month = int.parse(parts[2]!);
    final day = int.parse(parts[3]!);
    if (!_exists(year, month, day)) {
      throw FormatException('Not a real date', text);
    }
    return Day(year, month, day);
  }

  const Day._(this._date);

  /// Reads a date, or gives null for anything else.
  static Day? tryParse(String? text) {
    if (text == null) return null;
    try {
      return Day.parse(text);
    } on FormatException {
      return null;
    }
  }

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;

  /// Monday is 1 and Sunday is 7, as in [DateTime].
  int get weekday => _date.weekday;

  Day addDays(int count) => Day._(DateTime.utc(year, month, day + count));

  int daysSince(Day other) => _date.difference(other._date).inDays;

  /// The first day of this week, when weeks begin on [firstWeekday].
  Day weekStart(int firstWeekday) => addDays(-((weekday - firstWeekday) % 7));

  static bool _exists(int year, int month, int day) =>
      month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(year, month);

  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  @override
  int compareTo(Day other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is Day && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  @override
  String toString() =>
      '${'$year'.padLeft(4, '0')}-${'$month'.padLeft(2, '0')}-'
      '${'$day'.padLeft(2, '0')}';
}
