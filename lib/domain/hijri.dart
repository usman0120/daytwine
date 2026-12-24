import 'package:daytwine/domain/day.dart';
import 'package:meta/meta.dart';

/// A date of the Umm al-Qura calendar (P4).
@immutable
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  /// The date of [day], moved by [shift] days where the moon was seen on
  /// another evening. Null outside the years that are known.
  static HijriDate? of(Day day, {int shift = 0}) {
    var left = day.daysSince(_first) + shift;
    if (left < 0) return null;
    for (final (y, months) in _months.indexed) {
      for (var m = 0; m < 12; m++) {
        final length = months[m] == '1' ? 30 : 29;
        if (left < length) return HijriDate(_firstYear + y, m + 1, left + 1);
        left -= length;
      }
    }
    return null;
  }

  static const ramadan = 9;

  static final _first = Day(2017, 9, 21);
  static const _firstYear = 1439;

  /// The twelve months of each year. A 1 has 30 days, and a 0 has 29.
  /// Made by `tool/hijri_months.js` from the Umm al-Qura data of ICU.
  static const _months = [
    '101110101001',
    '010111010100',
    '101011011010',
    '010101011010',
    '101010101011',
    '010110010101',
    '011101001001',
    '011101100100',
    '101110101010',
    '010110110101',
    '001010110110',
    '101001010110',
    '111001001101',
    '101100100101',
    '101101010010',
    '101101101010',
    '010110101101',
    '001010101110',
    '100100101111',
    '010010010111',
    '011001001011',
    '011010100101',
    '011010101100',
    '101011010110',
    '010101011101',
    '010010011101',
    '101001001101',
    '110100010110',
    '110110010101',
    '010110101010',
    '010110110101',
    '001011011010',
    '100101011011',
    '010010101101',
    '010110010101',
    '011011001010',
    '011011100100',
    '101011101010',
    '010011110101',
    '001010110110',
    '100101010110',
    '101010101010',
    '101101010100',
    '101111010010',
    '010111011001',
    '001011101010',
    '100101101101',
    '010010101101',
    '101010010101',
    '101101001010',
    '101110100101',
    '010110110010',
    '100110110101',
    '010011010110',
    '101010010111',
    '010101000111',
    '011010010011',
    '011101001001',
    '101101010101',
    '010101101010',
    '101001101011',
    '010100101011',
  ];

  final int year;

  /// Muharram is 1 and Ramadan is 9.
  final int month;
  final int day;

  /// Where this date falls. Null outside the years that are known.
  Day? toDay({int shift = 0}) {
    final y = year - _firstYear;
    if (y < 0 || y >= _months.length) return null;
    var days = day - 1 - shift;
    for (final months in _months.take(y)) {
      days += _length(months);
    }
    return _first.addDays(days + _length(_months[y].substring(0, month - 1)));
  }

  static int _length(String months) =>
      29 * months.length + '1'.allMatches(months).length;

  /// 29 or 30.
  int get daysInMonth => _months[year - _firstYear][month - 1] == '1' ? 30 : 29;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}
