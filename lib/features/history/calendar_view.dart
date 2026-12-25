import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:meta/meta.dart';

enum CalendarView { day, week, month, year }

/// The days [view] shows around [day].
DayRange rangeOf(CalendarView view, Day day, int firstWeekday) {
  switch (view) {
    case CalendarView.day || CalendarView.week:
      final start = day.weekStart(firstWeekday);
      return (from: start, to: start.addDays(6));
    case CalendarView.month:
      return (
        from: Day(day.year, day.month, 1),
        to: Day(day.year, day.month, Day.daysInMonth(day.year, day.month)),
      );
    case CalendarView.year:
      return (from: Day(day.year, 1, 1), to: Day(day.year, 12, 31));
  }
}

/// The same place one period earlier or later. A month that is too short
/// gives its last day.
Day movedBy(CalendarView view, Day day, int count) {
  Day inMonth(int year, int month) {
    final first = DateTime.utc(year, month);
    final last = Day.daysInMonth(first.year, first.month);
    return Day(first.year, first.month, day.day < last ? day.day : last);
  }

  return switch (view) {
    CalendarView.day || CalendarView.week => day.addDays(7 * count),
    CalendarView.month => inMonth(day.year, day.month + count),
    CalendarView.year => inMonth(day.year + count, day.month),
  };
}

/// What one square of the week grid shows.
enum Square {
  done,
  partlyDone,
  missed,
  excused,
  paused,

  /// Today and not finished, or a free day of "3 times a week".
  open,
  toCome,

  /// Not planned on that day.
  none,
}

Square squareOf(RoutineDays routine, Day day, Day today) =>
    switch (routine.judge.resultOn(day).status) {
      DayStatus.notDue => Square.none,
      DayStatus.paused => Square.paused,
      _ when day > today => Square.toCome,
      DayStatus.done => Square.done,
      DayStatus.partlyDone => Square.partlyDone,
      DayStatus.missed => Square.missed,
      DayStatus.excused || DayStatus.skipped => Square.excused,
      DayStatus.open || DayStatus.free || DayStatus.unknown => Square.open,
    };

/// What one day of the month shows. Two equal days look the same, so a day
/// that did not change is not drawn again.
@immutable
class MonthDay {
  const MonthDay({
    required this.day,
    required this.count,
    required this.colours,
    required this.isFuture,
    required this.isResting,
    this.hasRing = true,
  });

  factory MonthDay.of(Day day, List<RoutineDays> routines, Day today) {
    final rows = rowsOn(day, routines);
    final isFuture = day > today;
    return MonthDay(
      day: day,
      count: countOf(rows),
      colours: isFuture
          ? const []
          : [
              for (final routine in routines)
                if (routine.judge.resultOn(day).status == DayStatus.done)
                  colourOf(routine),
            ].take(mostLines).toList(),
      isFuture: isFuture,
      isResting:
          !isFuture &&
          rows.isNotEmpty &&
          rows.every((row) => row.result.status.isNeutral) &&
          rows.any((row) => row.result.status != DayStatus.free),
    );
  }

  /// The same day when only one routine is shown: three lines of one colour,
  /// and no ring, because every finished day would have one.
  MonthDay alone() => MonthDay(
    day: day,
    count: count,
    colours: [for (final colour in colours) ...List.filled(3, colour)],
    isFuture: isFuture,
    isResting: isResting,
    hasRing: false,
  );

  /// More lines would not fit in a square.
  static const mostLines = 5;

  final Day day;
  final DayCount count;

  /// One line for each finished routine.
  final List<RoutineColour> colours;
  final bool isFuture;

  /// Paused, or everything was excused.
  final bool isResting;
  final bool hasRing;

  bool get isFull => !isFuture && count.total > 0 && count.done == count.total;

  @override
  bool operator ==(Object other) =>
      other is MonthDay &&
      other.day == day &&
      other.count == count &&
      other.isFuture == isFuture &&
      other.isResting == isResting &&
      other.colours.length == colours.length &&
      Iterable<int>.generate(colours.length)
          .every((i) => other.colours[i] == colours[i]);

  @override
  int get hashCode =>
      Object.hash(day, count, isFuture, isResting, Object.hashAll(colours));
}

/// One small month of the year view.
@immutable
class YearMonth {
  const YearMonth(this.first, this.fills, this.count);

  factory YearMonth.of(Day first, List<RoutineDays> routines, Day today) {
    var done = 0;
    var total = 0;
    final fills = <double?>[];
    for (var i = 0; i < Day.daysInMonth(first.year, first.month); i++) {
      final day = first.addDays(i);
      if (day > today) {
        fills.add(null);
        continue;
      }
      final rows = rowsOn(day, routines);
      final count = countOf(rows);
      done += count.done;
      // What is still open was not missed, just as in Insights.
      total += rows.where((row) => _isDecided(row.result.status)).length;
      fills.add(count.total == 0 ? null : count.done / count.total);
    }
    return YearMonth(first, fills, (done: done, total: total));
  }

  static bool _isDecided(DayStatus status) =>
      !status.isNeutral &&
      status != DayStatus.open &&
      status != DayStatus.unknown;

  final Day first;

  /// How full each day was, from 0 to 1. Null when nothing was planned.
  final List<double?> fills;
  final DayCount count;

  double? get part => count.total == 0 ? null : count.done / count.total;

  @override
  bool operator ==(Object other) =>
      other is YearMonth &&
      other.first == first &&
      other.count == count &&
      Iterable<int>.generate(fills.length)
          .every((i) => other.fills[i] == fills[i]);

  @override
  int get hashCode => Object.hash(first, count, Object.hashAll(fills));
}

/// What a tap on [square] makes of it before it is saved.
Square nextSquare(
  Square square, {
  required bool canExcuse,
  required bool canBeDone,
}) {
  final empty = canExcuse ? Square.missed : Square.open;
  final first = canBeDone ? Square.done : empty;
  return switch (square) {
    Square.done => empty,
    Square.missed || Square.partlyDone when canExcuse => Square.excused,
    _ => first,
  };
}
