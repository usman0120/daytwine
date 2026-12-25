import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sample_day.dart';

void main() {
  final today = Day(2027, 1, 26);

  group('moving', () {
    test('a month keeps the day, or takes its last one', () {
      Day month(Day day, int by) => movedBy(CalendarView.month, day, by);
      expect(month(Day(2027, 1, 31), 1), Day(2027, 2, 28));
      expect(month(Day(2028, 1, 31), 1), Day(2028, 2, 29));
      expect(month(Day(2027, 1, 15), -1), Day(2026, 12, 15));
      expect(movedBy(CalendarView.year, Day(2028, 2, 29), 1), Day(2029, 2, 28));
      expect(movedBy(CalendarView.week, today, -1), Day(2027, 1, 19));
    });

    test('a week begins on the chosen day', () {
      expect(rangeOf(CalendarView.week, today, DateTime.sunday), (
        from: Day(2027, 1, 24),
        to: Day(2027, 1, 30),
      ));
      expect(rangeOf(CalendarView.week, today, DateTime.monday), (
        from: Day(2027, 1, 25),
        to: Day(2027, 1, 31),
      ));
      expect(
        rangeOf(CalendarView.month, Day(2028, 2, 10), 7).to,
        Day(2028, 2, 29),
      );
    });
  });

  test('a square goes around, or only on and off', () {
    List<Square> tour({required bool canExcuse, bool canBeDone = true}) {
      final seen = <Square>[];
      var square = canExcuse ? Square.missed : Square.open;
      for (var i = 0; i < 3; i++) {
        square = nextSquare(square, canExcuse: canExcuse, canBeDone: canBeDone);
        seen.add(square);
      }
      return seen;
    }

    expect(tour(canExcuse: true), [Square.excused, Square.done, Square.missed]);
    expect(tour(canExcuse: false), [Square.done, Square.open, Square.done]);
    expect(tour(canExcuse: true, canBeDone: false), [
      Square.excused,
      Square.missed,
      Square.excused,
    ]);
  });

  group('the sample month', () {
    late AppDatabase db;
    late List<RoutineDays> routines;

    setUp(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await addSampleDay(db, month: true);
      routines = await watchRoutineDays(
        db,
        from: Day(2027, 1, 1),
        to: Day(2027, 12, 31),
        today: today,
      ).first;
    });
    tearDown(() => db.close());

    test('full, resting, missed and coming days', () {
      final full = MonthDay.of(Day(2027, 1, 20), routines, today);
      expect(full.isFull, isTrue);
      expect(full.colours, hasLength(MonthDay.mostLines));
      final resting = MonthDay.of(Day(2027, 1, 13), routines, today);
      expect((resting.isResting, resting.isFull), (true, false));
      final future = MonthDay.of(Day(2027, 1, 27), routines, today);
      expect((future.isFuture, future.isFull), (true, false));
      expect(future.colours, isEmpty);
      final missed = MonthDay.of(Day(2027, 1, 24), routines, today);
      expect((missed.isResting, missed.isFull), (false, false));
      expect(missed.colours, hasLength(4));
    });

    test('equal days are equal, so they are not drawn again', () {
      MonthDay of(int day) => MonthDay.of(Day(2027, 1, day), routines, today);
      expect(of(20), of(20));
      expect(of(20) == of(21), isFalse);
    });

    test('a month leaves out excused and coming days', () {
      final january = YearMonth.of(Day(2027, 1, 1), routines, today);
      expect(january.fills, hasLength(31));
      expect(january.fills[12], isNull);
      expect(january.fills[19], 1);
      expect(january.fills[30], isNull);
      final february = YearMonth.of(Day(2027, 2, 1), routines, today);
      expect(february.part, isNull);
      // The same share as Insights: what is open today was not missed.
      final all = [
        for (var i = 1; i <= today.day; i++)
          tallyOn(Day(2027, 1, i), [
            for (final r in routines)
              (id: r.id, judge: r.judge, prayer: r.prayer),
          ]),
      ].reduce((a, b) => a + b);
      expect(all.open, greaterThan(0));
      expect(january.part, all.part);
    });
  });

  test('a full year is read and counted in under 300 ms (H2)', () async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await addSampleDay(db);
    final end = Day(2027, 12, 31);
    await db.batch((batch) {
      for (var day = Day(2027, 1, 27); day <= end; day = day.addDays(1)) {
        for (final id in ['fajr', 'dhuhr', 'asr', 'call', 'water', 'meals']) {
          batch.insert(
            db.events,
            EventsCompanion.insert(
              id: '$id-$day',
              spaceId: 'personal',
              routineId: id,
              day: '$day',
              action: 'done',
              amount: const Value(10),
              doneAt: 1800000000,
              loggedAt: 1800000000,
              zone: 'Asia/Riyadh',
              source: 'app',
            ),
          );
        }
      }
    });
    Future<int> once() async {
      final watch = Stopwatch()..start();
      final routines = await watchRoutineDays(
        db,
        from: Day(2027, 1, 1),
        to: end,
        today: end,
      ).first;
      for (var month = 1; month <= 12; month++) {
        YearMonth.of(Day(2027, month, 1), routines, end);
      }
      return watch.elapsedMilliseconds;
    }

    await once();
    final times = [await once(), await once(), await once()]..sort();
    // The best of three: other programs may slow one run.
    expect(times.first, lessThan(300));
    printOnFailure('$times');
    // Kept in the output to follow it over time.
    // ignore: avoid_print
    print('year: $times ms');
  });
}
