import 'dart:math' as math;

import 'package:daytwine/domain/day.dart';
import 'package:meta/meta.dart';

/// When a routine is due (R3).
@immutable
sealed class RepeatRule {
  const RepeatRule();

  /// Reads the text made by [encode]. Throws a [FormatException] if damaged.
  factory RepeatRule.decode(String text) {
    try {
      return switch (text.split(':')) {
        ['daily'] => const Daily(),
        ['weekdays', final days] => Weekdays(
          days.split(',').map(int.parse).toSet(),
        ),
        ['week', final times] => TimesPerWeek(int.parse(times)),
        ['every', final days] => EveryNDays(int.parse(days)),
        ['monthly', final day] => Monthly(int.parse(day)),
        ['yearly', final date] => switch (date.split('-')) {
          [final month, final day] => Yearly(int.parse(month), int.parse(day)),
          _ => throw FormatException('Unknown repeat rule', text),
        },
        ['once', final day] => Once(Day.parse(day)),
        _ => throw FormatException('Unknown repeat rule', text),
      };
      // The constructors already know what is possible.
      // ignore: avoid_catching_errors
    } on ArgumentError {
      throw FormatException('Impossible repeat rule', text);
    }
  }

  /// Whether the routine can be done on [day], when it began on [start].
  bool isDue(Day day, {required Day start}) =>
      day >= start && _matches(day, start);

  bool _matches(Day day, Day start);

  /// True when only the whole week can be missed, never a single day.
  bool get isJudgedByWeek => false;

  String encode();

  @override
  bool operator ==(Object other) =>
      other is RepeatRule && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;

  @override
  String toString() => encode();
}

class Daily extends RepeatRule {
  const Daily();

  @override
  bool _matches(Day day, Day start) => true;

  @override
  String encode() => 'daily';
}

class Weekdays extends RepeatRule {
  Weekdays(Set<int> days) : days = Set.unmodifiable(days.toList()..sort()) {
    if (days.isEmpty) throw ArgumentError('Choose at least one weekday');
    for (final day in days) {
      RangeError.checkValueInInterval(day, 1, 7, 'day');
    }
  }

  /// Monday is 1 and Sunday is 7.
  final Set<int> days;

  @override
  bool _matches(Day day, Day start) => days.contains(day.weekday);

  @override
  String encode() => 'weekdays:${days.join(',')}';
}

class TimesPerWeek extends RepeatRule {
  TimesPerWeek(this.times) {
    RangeError.checkValueInInterval(times, 1, 7, 'times');
  }

  final int times;

  @override
  bool _matches(Day day, Day start) => true;

  @override
  bool get isJudgedByWeek => true;

  @override
  String encode() => 'week:$times';
}

class EveryNDays extends RepeatRule {
  EveryNDays(this.days) {
    if (days < 1) throw ArgumentError.value(days, 'days');
  }

  final int days;

  @override
  bool _matches(Day day, Day start) => day.daysSince(start) % days == 0;

  @override
  String encode() => 'every:$days';
}

/// Due on [dayOfMonth], or on the last day of a month that is too short.
class Monthly extends RepeatRule {
  Monthly(this.dayOfMonth) {
    RangeError.checkValueInInterval(dayOfMonth, 1, 31, 'dayOfMonth');
  }

  final int dayOfMonth;

  @override
  bool _matches(Day day, Day start) =>
      day.day == math.min(dayOfMonth, Day.daysInMonth(day.year, day.month));

  @override
  String encode() => 'monthly:$dayOfMonth';
}

/// Due once a year. 29 February becomes 28 February in other years.
class Yearly extends RepeatRule {
  Yearly(this.month, this.day) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    // 2028 is a leap year, so 29 February is allowed.
    RangeError.checkValueInInterval(
      day,
      1,
      Day.daysInMonth(2028, month),
      'day',
    );
  }

  final int month;
  final int day;

  @override
  bool _matches(Day day, Day start) =>
      day.month == month &&
      day.day == math.min(this.day, Day.daysInMonth(day.year, month));

  @override
  String encode() =>
      'yearly:${'$month'.padLeft(2, '0')}-${'$day'.padLeft(2, '0')}';
}

class Once extends RepeatRule {
  const Once(this.day);

  final Day day;

  @override
  bool _matches(Day day, Day start) => day == this.day;

  @override
  String encode() => 'once:$day';
}
