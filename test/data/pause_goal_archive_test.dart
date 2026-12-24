import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  final today = Day(2027, 1, 26);
  final Clock clock = SampleClock();
  late AppDatabase db;
  late DayLog log;

  setUp(() async {
    db = openTestDatabase();
    await addSampleDay(db);
    log = DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
  });

  Future<DayStatus> statusOf(String id, Day day) async {
    final routines = await readRoutineDays(
      db,
      from: Day(2027, 1, 1),
      to: today.addDays(40),
      today: today,
    );
    return routines.firstWhere((r) => r.id == id).judge.resultOn(day).status;
  }

  Future<List<String>> outbox() async => [
    for (final row in await db.select(db.outbox).get()) row.path,
  ];

  group('pause (R8)', () {
    late PauseStore store;
    setUp(() => store = PauseStore(db));

    test('rests the chosen days, and what was done stays done', () async {
      await store.start(today: today, reason: PauseReason.travel, days: 3);
      expect(await statusOf('asr', today), DayStatus.paused);
      expect(await statusOf('fajr', today), DayStatus.done);
      expect(await statusOf('asr', today.addDays(2)), DayStatus.paused);
      expect(await statusOf('asr', today.addDays(3)), DayStatus.open);
      expect(await statusOf('asr', today.addDays(-2)), DayStatus.missed);
      final now = await store.watch(today).first;
      expect((now!.to, now.reason), (today.addDays(2), PauseReason.travel));
    });

    test('without an end it lasts until the person returns', () async {
      final before = today.addDays(-5);
      await store.start(today: before, reason: PauseReason.illness);
      expect(await statusOf('asr', today.addDays(30)), DayStatus.paused);
      expect(await statusOf('asr', today.addDays(-2)), DayStatus.paused);
      await store.end(today: today);
      expect(await statusOf('asr', today), DayStatus.open);
      expect(await statusOf('asr', today.addDays(-2)), DayStatus.paused);
      expect(await store.watch(today).first, isNull);
    });

    test('ended on its first day, it never was', () async {
      await store.start(today: today, reason: PauseReason.rest, days: 7);
      await store.end(today: today);
      expect(await db.select(db.pauses).get(), isEmpty);
    });

    test('one routine rests alone', () async {
      await store.start(
        today: today,
        reason: PauseReason.rest,
        days: 3,
        routineId: 'asr',
      );
      expect(await statusOf('asr', today), DayStatus.paused);
      expect(await statusOf('study', today), DayStatus.open);
      expect(await store.watch(today).first, isNull);
      expect(await store.watch(today, routineId: 'asr').first, isNotNull);
    });

    test('a second pause takes the place of the first', () async {
      await store.start(today: today, reason: PauseReason.rest, days: 7);
      await store.start(today: today, reason: PauseReason.travel, days: 3);
      expect(await db.select(db.pauses).get(), hasLength(1));
    });

    test('the queue for sync never holds the reason', () async {
      await store.start(today: today, reason: PauseReason.illness, days: 3);
      final rows = await db.select(db.outbox).get();
      expect(rows.single.path, startsWith('spaces/personal/pauses/'));
      expect(rows.single.payload, isNot(contains('illness')));
    });
  });

  group('goals (R12)', () {
    late GoalStore store;
    setUp(() => store = GoalStore(db));

    Future<void> add(String routine, double amount, {String? id, Day? to}) =>
        store.save(
          id: id,
          routineId: routine,
          amount: amount,
          from: Day(2027, 1, 1),
          to: to ?? Day(2027, 1, 31),
        );

    test('normal logs add up, and taking one back counts too', () async {
      await add('study', 1200);
      Future<GoalProgress> now() async =>
          (await store.watch(today).first).single.progress;
      expect((await now()).total, 4 * 30);
      const slot = (routineId: 'study', slot: 0);
      final key = (routineId: slot.routineId, day: today, slot: slot.slot);
      await log.add(key, [const NewLog.done(amount: 45)]);
      expect((await now()).total, 4 * 30 + 45);
      await log.replace(key, const []);
      expect((await now()).total, 4 * 30);
    });

    test('the one that ends first is at the top', () async {
      await add('study', 100, to: Day(2027, 12, 31));
      await add('fajr', 25);
      expect(
        [for (final g in await store.watch(today).first) g.routine.id],
        ['fajr', 'study'],
      );
    });

    test('it can be changed and deleted, and both are queued', () async {
      await add('fajr', 25, id: 'g');
      await add('fajr', 20, id: 'g');
      expect((await store.watch(today).first).single.progress.goal.amount, 20);
      await store.delete('g');
      expect(await store.watch(today).first, isEmpty);
      // Goals are private, so they never go to a space.
      expect(await outbox(), List.filled(3, 'private/goals/g'));
    });
  });

  group('archive (R1)', () {
    late RoutineStore store;
    setUp(() => store = RoutineStore(db, clock: clock));

    Future<RoutineDays?> find(String id) async => [
      for (final r in await readRoutineDays(db, to: today, today: today))
        if (r.id == id) r,
    ].firstOrNull;

    test('it leaves today and keeps the past', () async {
      final back = await store.archive('asr', today: today);
      expect((await find('asr'))!.isArchived, isTrue);
      expect(await statusOf('asr', today), DayStatus.notDue);
      expect(await statusOf('asr', today.addDays(-1)), DayStatus.done);
      expect(await statusOf('asr', today.addDays(-2)), DayStatus.missed);
      await back();
      expect((await find('asr'))!.isArchived, isFalse);
      expect(await statusOf('asr', today), DayStatus.open);
    });

    test('a day that was already logged still counts', () async {
      await store.archive('fajr', today: today);
      expect(await statusOf('fajr', today), DayStatus.done);
      expect(await statusOf('fajr', today.addDays(1)), DayStatus.notDue);
    });

    test('one that was never done is gone from every view', () async {
      const key = 'study';
      final events = await db.select(db.events).get();
      for (final event in events.where((e) => e.routineId == key)) {
        await log.replace((
          routineId: key,
          day: Day.parse(event.day),
          slot: 0,
        ), const []);
      }
      await store.archive(key, today: today);
      expect(await find(key), isNull);
    });
  });
}
