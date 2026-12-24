import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  late AppDatabase db;
  late SampleClock clock;
  late DayLog log;
  late TimerStore store;
  final today = Day(2027, 1, 26);
  const study = (routineId: 'study', slot: 0);
  final start = SampleClock().nowUtc();

  setUp(() async {
    db = openTestDatabase();
    await addSampleDay(db);
    clock = SampleClock(start);
    log = DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
    store = TimerStore(db, log, clock: clock);
  });

  FocusTimer running() => FocusTimer(day: today, goal: 30).start(start);

  Future<List<EventRow>> logged() => liveEvents(db, 'study', today);

  test('is still there after the app was closed', () async {
    await store.save(study, running());
    final again = TimerStore(db, log, clock: clock);
    final timer = (await again.watch().first)[study]!;
    expect(
      timer.elapsed(start.add(const Duration(hours: 1))),
      const Duration(hours: 1),
    );
  });

  test('finishing logs the minutes once and ends it (R11)', () async {
    await store.save(study, running());
    clock.now = start.add(const Duration(minutes: 12, seconds: 20));
    expect(await store.finish(study, running()), 12);
    expect([for (final e in await logged()) e.amount], [12]);
    expect(await store.watch().first, isEmpty);
  });

  test('a slip of a few seconds logs nothing', () async {
    await store.save(study, running());
    clock.now = start.add(const Duration(seconds: 5));
    expect(await store.finish(study, running()), 0);
    expect(await logged(), isEmpty);
    expect(await store.watch().first, isEmpty);
  });

  test('past midnight the minutes stay on the day it began', () async {
    clock.now = start.add(const Duration(hours: 9));
    await store.finish(study, running());
    expect(await logged(), hasLength(1));
  });

  test('the timer stays when its minutes cannot be saved', () async {
    await store.save(study, running());
    clock.now = start.add(const Duration(minutes: 12));
    await db.customStatement(
      'CREATE TRIGGER broken BEFORE INSERT ON outbox '
      "BEGIN SELECT RAISE(ABORT, 'full'); END",
    );
    await expectLater(
      store.finish(study, running()),
      throwsA(isA<SqliteException>()),
    );
    expect(await store.watch().first, contains(study));
    expect(await logged(), isEmpty);
  });

  test('a timer and a reason follow a time that moves', () async {
    await store.save(study, running());
    final reason = Reason(kind: ReasonKind.busy);
    await log.excuse((routineId: 'study', day: today, slot: 0), reason: reason);
    final routines = RoutineStore(db, clock: clock);
    final draft = (await routines.read('study', today: today)).draft;
    await routines.save(
      'study',
      draft.copyWith(slots: [ExactTime(8 * 60), ...draft.slots]),
      today: today,
    );
    expect((await store.watch().first).keys, [(routineId: 'study', slot: 1)]);
    expect(
      await log.watchReason((routineId: 'study', day: today, slot: 1)).first,
      reason,
    );
    expect(
      await log.watchReason((routineId: 'study', day: today, slot: 0)).first,
      isNull,
    );
  });
}
