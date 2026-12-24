import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  late AppDatabase db;
  late DayLog log;
  final today = Day(2027, 1, 26);
  final water = (routineId: 'water', day: today, slot: 0);
  final asr = (routineId: 'asr', day: today, slot: 0);

  setUp(() async {
    db = openTestDatabase();
    await addSampleDay(db);
    log = DayLog(db, clock: SampleClock(), zoneName: () async => 'Asia/Riyadh');
  });

  Future<SlotResult> resultOf(DaySlot slot) async {
    final routines = await watchRoutineDays(
      db,
      from: today.addDays(-6),
      today: today,
    ).first;
    return routines
        .singleWhere((r) => r.id == slot.routineId)
        .judge
        .resultOn(slot.day)
        .slots[slot.slot];
  }

  Future<List<EventRow>> eventsOf(DaySlot slot) =>
      (db.select(db.events)..where(
            (e) =>
                e.routineId.equals(slot.routineId) &
                e.day.equals('${slot.day}'),
          ))
          .get();

  test('one tap saves the event and its outbox row (R5)', () async {
    await log.add(asr, const [NewLog.done()]);
    final event = (await eventsOf(asr)).single;
    final sent = await db.select(db.outbox).getSingle();

    expect((await resultOf(asr)).status, DayStatus.done);
    expect((event.zone, event.source), ('Asia/Riyadh', 'app'));
    expect(event.doneAt, SampleClock().nowUtc().millisecondsSinceEpoch ~/ 1000);
    expect(sent.path, 'spaces/me/days/2027-01-26');
    expect(jsonDecode(sent.payload), {'event': event.id});
  });

  test('neither is saved when the outbox row fails', () async {
    await db.customStatement(
      'CREATE TRIGGER broken BEFORE INSERT ON outbox '
      "BEGIN SELECT RAISE(ABORT, 'full'); END",
    );
    await expectLater(
      log.add(asr, const [NewLog.done()]),
      throwsA(isA<SqliteException>()),
    );
    expect(await eventsOf(asr), isEmpty);
  });

  test('taking back adds void events and keeps the old ones (R6)', () async {
    final before = await eventsOf(water);
    expect((await resultOf(water)).amount, 6);
    await log.replace(water, const []);
    final after = await eventsOf(water);

    expect((await resultOf(water)).amount, 0);
    expect(after, containsAll(before));
    expect(
      [for (final e in after.skip(before.length)) (e.action, e.targetEvent)],
      [for (final e in before) ('void', e.id)],
    );
    expect(await db.select(db.outbox).get(), hasLength(before.length));
  });

  test('replacing twice takes back only what still counts', () async {
    await log.replace(asr, const [NewLog.excuse()]);
    await log.replace(asr, const [NewLog.done()]);
    expect(
      [for (final e in await eventsOf(asr)) e.action],
      ['excuse', 'void', 'done'],
    );
    expect((await resultOf(asr)).status, DayStatus.done);
  });

  test('a corrected past day is marked as added later (R7)', () async {
    final yesterday = (routineId: 'asr', day: today.addDays(-1), slot: 0);
    await log.replace(yesterday, const [NewLog.excuse()], later: true);
    expect((await eventsOf(yesterday)).last.source, 'later');
    expect((await resultOf(yesterday)).status, DayStatus.excused);
  });

  test('screens hear about every change, and only see routines I do', () async {
    final amounts = <double>[];
    final subscription = watchRoutineDays(db, from: today, today: today).listen(
      (routines) {
        expect([for (final r in routines) r.id], isNot(contains('helped')));
        amounts.add(
          routines
              .singleWhere((r) => r.id == 'water')
              .judge
              .resultOn(today)
              .amount,
        );
      },
    );
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    await log.add(water, const [NewLog.done(amount: 2)]);
    await pumpEventQueue();
    expect(amounts.first, 6);
    expect(amounts.last, 8);
  });
}
