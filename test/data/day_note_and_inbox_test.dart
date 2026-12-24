import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/week_choice.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  final today = Day(2027, 1, 26);
  final clock = SampleClock();
  late AppDatabase db;

  setUp(() async {
    db = openTestDatabase();
    await addSampleDay(db);
  });

  group('finishing a day (U1)', () {
    late DayNoteStore store;
    setUp(() => store = DayNoteStore(db, clock: clock));

    test('keeps mood, note and reasons, and all are optional', () async {
      await store.finish(today, mood: null, note: ' ');
      var saved = await store.read(today);
      expect((saved.mood, saved.note, saved.isClosed), (null, '', true));
      const water = (routineId: 'water', slot: 0);
      await store.finish(
        today,
        mood: 4,
        note: 'A good day',
        reasons: {
          (routineId: water.routineId, day: today, slot: 0): Reason(
            kind: ReasonKind.busy,
            words: 'Guests',
          ),
        },
      );
      saved = await store.read(today);
      expect((saved.mood, saved.note), (4, 'A good day'));
      expect(saved.reasons[('water', 0)]!.words, 'Guests');
      expect(
        () => store.finish(today, mood: 1, note: 'x' * 141),
        throwsArgumentError,
      );
    });

    test('writes no event, and nothing private goes to the outbox', () async {
      final before = (await db.select(db.events).get()).length;
      await store.finish(
        today,
        mood: 1,
        note: 'secret',
        reasons: {
          (routineId: 'water', day: today, slot: 0): Reason(
            kind: ReasonKind.unwell,
          ),
        },
      );
      expect((await db.select(db.events).get()).length, before);
      for (final row in await db.select(db.outbox).get()) {
        expect('${row.path} ${row.payload}', isNot(contains('secret')));
        expect('${row.path} ${row.payload}', isNot(contains('unwell')));
      }
    });
  });

  group('milestones (J3)', () {
    test('stay after a log is taken back', () async {
      final store = MilestoneStore(db);
      final log = DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
      for (final id in ['water', 'meals', 'asr', 'study', 'call']) {
        await log.add(
          (routineId: id, day: today, slot: 0),
          const [NewLog.done(amount: 60)],
        );
      }
      await store.refresh(today: today);
      Future<Day> fullDay() async => (await store.watch().first)
          .singleWhere((m) => m.milestone.kind == MilestoneKind.fullDay)
          .on;
      final on = await fullDay();
      await log.replace((routineId: 'asr', day: on, slot: 0), const []);
      await store.refresh(today: today);
      expect(await fullDay(), on);
      await store.markSeen();
      expect((await store.watch().first).any((m) => m.isNew), isFalse);
    });
  });

  group('notifications', () {
    late InboxStore store;
    setUp(() => store = InboxStore(db, clock: clock));

    test('tell once that the week is ready (J4)', () async {
      await store.newDay(today: today, firstWeekday: DateTime.sunday);
      await store.newDay(today: today, firstWeekday: DateTime.sunday);
      final entry = (await store.watch().first).single;
      expect((entry.kind, entry.ref), (InboxKind.recap, '2027-01-17'));
      expect(entry.isNew, isTrue);
      await store.markRead();
      expect((await store.watch().first).single.isNew, isFalse);
    });

    test('are silent about an empty week, and old ones go', () async {
      await store.newDay(today: Day(2026, 1, 1), firstWeekday: DateTime.sunday);
      expect(await store.watch().first, isEmpty);
      await store.add('old', InboxKind.recap, at: DateTime.utc(2026, 10));
      await store.newDay(today: today, firstWeekday: DateTime.sunday);
      expect((await store.watch().first).map((e) => e.id), [
        'recap/2027-01-17',
      ]);
    });
  });

  test('the small thing belongs to one week (J4)', () async {
    final choice = WeekChoice(db);
    final week = Day(2027, 1, 17);
    await choice.choose(week, 'early');
    expect(await choice.watch(week).first, 'early');
    expect(await choice.watch(week.addDays(7)).first, isNull);
  });
}
