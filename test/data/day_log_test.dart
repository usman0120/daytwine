import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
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
      to: today,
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
    expect(sent.path, 'spaces/personal/days/2027-01-26');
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
    await log.excuse(asr, takeBack: true);
    await log.replace(asr, const [NewLog.done()]);
    expect(
      [for (final e in await eventsOf(asr)) e.action],
      ['excuse', 'void', 'done'],
    );
    expect((await resultOf(asr)).status, DayStatus.done);
  });

  test('a corrected past day is marked as added later (R7)', () async {
    final yesterday = (routineId: 'asr', day: today.addDays(-1), slot: 0);
    await log.excuse(yesterday, takeBack: true, later: true);
    expect((await eventsOf(yesterday)).last.source, 'later');
    expect((await resultOf(yesterday)).status, DayStatus.excused);
  });

  test('another time is kept, with the time it was entered (R7)', () async {
    final now = SampleClock().nowUtc();
    final early = now.subtract(const Duration(hours: 2));
    await log.replace(asr, [NewLog.done(at: early)]);
    final event = (await eventsOf(asr)).single;
    final result = await resultOf(asr);

    expect(event.doneAt, early.millisecondsSinceEpoch ~/ 1000);
    expect(event.loggedAt, now.millisecondsSinceEpoch ~/ 1000);
    expect((result.doneAt, result.addedLater), (early, true));
  });

  test('up to 15 minutes ago is not "Added later"', () async {
    final now = SampleClock().nowUtc();
    await log.replace(asr, [
      NewLog.done(at: now.subtract(const Duration(minutes: 15))),
    ]);
    expect((await resultOf(asr)).addedLater, isFalse);
  });

  test('a future time is refused, and nothing changes', () async {
    final soon = SampleClock().nowUtc().add(const Duration(minutes: 1));
    await expectLater(
      log.replace(water, [NewLog.done(at: soon)]),
      throwsArgumentError,
    );
    expect((await resultOf(water)).amount, 6);
  });

  test('taking off starts with the last one and keeps its time', () async {
    final before = await resultOf(water);
    await log.add(water, const [NewLog.done(amount: 3)]);
    await log.takeOff(water, 1);
    expect((await resultOf(water)).amount, 8);
    await log.takeOff(water, 2);
    final after = await resultOf(water);
    expect((after.amount, after.doneAt), (6, before.doneAt));
    await log.takeOff(water, 100);
    expect((await resultOf(water)).amount, 0);
  });

  group('an excuse', () {
    final busy = Reason(kind: ReasonKind.busy, words: 'Guests');

    test('keeps its reason out of everything that is sent', () async {
      await log.excuse(asr, reason: busy);
      final event = (await eventsOf(asr)).single;
      final sent = await db.select(db.outbox).get();

      expect((await resultOf(asr)).status, DayStatus.excused);
      expect(await log.watchReason(asr).first, busy);
      expect('$event $sent', isNot(contains('Guests')));
      expect('$event $sent', isNot(contains('busy')));
    });

    test('keeps the part that was done', () async {
      await log.excuse(water, reason: busy);
      final result = await resultOf(water);
      expect((result.status, result.amount), (DayStatus.excused, 6));
    });

    test('ends when the routine is done after all', () async {
      await log.excuse(water, reason: busy);
      await log.add(water, const [NewLog.done()]);
      final result = await resultOf(water);
      expect((result.status, result.amount), (DayStatus.open, 7));
      expect(await log.watchReason(water).first, isNull);
    });

    test('can be changed or removed', () async {
      await log.excuse(asr, reason: busy);
      await log.excuse(asr, reason: Reason(kind: ReasonKind.unwell));
      expect((await log.watchReason(asr).first)!.kind, ReasonKind.unwell);
      await log.removeExcuse(asr);
      expect((await resultOf(asr)).status, DayStatus.open);
      expect(await log.watchReason(asr).first, isNull);
    });

    test('leaves the note and other reasons of the day alone', () async {
      await db
          .into(db.dayNotes)
          .insert(
            DayNotesCompanion.insert(
              day: '$today',
              note: const Value('A good day'),
            ),
          );
      await log.excuse(asr, reason: busy);
      await log.excuse(water, reason: busy);
      await log.removeExcuse(water);
      expect((await db.select(db.dayNotes).getSingle()).note, 'A good day');
      expect(await log.watchReason(asr).first, busy);
    });
  });

  test('screens hear about every change, and only see routines I do', () async {
    final amounts = <double>[];
    final subscription =
        watchRoutineDays(db, from: today, to: today, today: today).listen((
          routines,
        ) {
          expect([for (final r in routines) r.id], isNot(contains('helped')));
          amounts.add(
            routines
                .singleWhere((r) => r.id == 'water')
                .judge
                .resultOn(today)
                .amount,
          );
        });
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    await log.add(water, const [NewLog.done(amount: 2)]);
    await pumpEventQueue();
    expect(amounts.first, 6);
    expect(amounts.last, 8);
  });
}
