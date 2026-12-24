import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/routine_history.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  final today = Day(2027, 1, 26);
  final walk = RoutineDraft(start: today, name: ' Walk ');
  const morning = PartOfDay(DayPart.morning);
  const evening = PartOfDay(DayPart.evening);

  late AppDatabase db;
  late RoutineStore store;
  late DayLog log;

  setUp(() {
    db = openTestDatabase();
    store = RoutineStore(db, clock: SampleClock());
    log = DayLog(db, clock: SampleClock(), zoneName: () async => 'Asia/Riyadh');
  });

  Future<DayResult> result(String id, Day day) async =>
      (await readRoutineHistory(db, id)).judge(today: today).resultOn(day);

  group('add', () {
    test('the first routine makes the personal space (R1, R13)', () async {
      final id = await store.add(walk);
      await store.add(walk.copyWith(name: 'Read'));
      final space = await db.select(db.spaces).getSingle();
      expect((space.type, space.myRole), ('personal', 'doer'));

      final shown = await watchRoutineDays(
        db,
        from: today,
        to: today,
        today: today,
      ).first;
      expect([for (final r in shown) r.title], ['Walk', 'Read']);
      expect((await result(id, today)).status, DayStatus.open);
      expect(await db.select(db.reminders).get(), isEmpty);
      expect(
        (await db.select(db.outbox).get()).first.path,
        'spaces/${space.id}/routines/$id',
      );
    });

    test('every choice is read back the same', () async {
      final water = walk
          .withKind(TrackingKind.count)
          .copyWith(
            target: 2000,
            unit: () => 'ml',
            repeat: Weekdays(const {1, 3}),
            slots: const [morning, evening],
            colour: 'leaf',
            until: () => today.addDays(9),
            quickAmounts: [250, 500],
          );
      final saved = await store.read(await store.add(water), today: today);
      final draft = saved.draft;
      expect((draft.name, draft.kind), ('Walk', TrackingKind.count));
      expect((draft.target, draft.unit, draft.colour), (2000, 'ml', 'leaf'));
      expect(draft.repeat, Weekdays(const {1, 3}));
      expect(draft.slots, const [morning, evening]);
      expect(draft.until, today.addDays(9));
      expect(draft.quickAmounts, [250, 500]);
      expect((saved.hasStarted, saved.keepsKind), (true, false));
    });

    test('the least used colour comes next', () async {
      expect(await store.freshColour(['indigo', 'sky']), 'indigo');
      await store.add(walk.copyWith(colour: 'indigo'));
      expect(await store.freshColour(['indigo', 'sky']), 'sky');
    });
  });

  group('edit', () {
    test('the target changes from today, and past days keep 8 (R9)', () async {
      final yesterday = today.addDays(-1);
      final id = await store.add(
        walk.withKind(TrackingKind.count).copyWith(start: yesterday),
      );
      await log.add(
        (routineId: id, day: yesterday, slot: 0),
        const [NewLog.done(amount: 8)],
      );
      final saved = await store.read(id, today: today);
      expect(saved.keepsKind, isTrue);

      await store.save(id, saved.draft.copyWith(target: 10), today: today);
      expect((await result(id, yesterday)).status, DayStatus.done);
      expect((await result(id, today)).target, 10);

      // A second edit on the same day replaces the first.
      await store.save(id, saved.draft.copyWith(target: 12), today: today);
      final versions = await db.select(db.routineVersions).get();
      expect([for (final v in versions) v.target], [8, 12]);
    });

    test('a new name or colour makes no new version', () async {
      final id = await store.add(walk.copyWith(start: today.addDays(-3)));
      final saved = await store.read(id, today: today);
      await store.save(
        id,
        saved.draft.copyWith(name: 'Long walk', colour: 'rose'),
        today: today,
      );
      expect(await db.select(db.routineVersions).get(), hasLength(1));
      final routine = await db.select(db.routines).getSingle();
      expect((routine.title, routine.colour), ('Long walk', 'rose'));
    });

    test('the type stays once past days depend on it', () async {
      final id = await store.add(walk.copyWith(start: today.addDays(-1)));
      final saved = await store.read(id, today: today);
      await expectLater(
        store.save(id, saved.draft.withKind(TrackingKind.timer), today: today),
        throwsArgumentError,
      );
      expect((await db.select(db.routines).getSingle()).kind, 'tick');
    });

    test('before any log on its first day, everything can change', () async {
      final id = await store.add(walk);
      await store.save(id, walk.withKind(TrackingKind.timer), today: today);
      final row = await db.select(db.routines).getSingle();
      expect(row.kind, 'timer');
      expect((await result(id, today)).target, 30);
    });

    test('a routine that has not begun can start later', () async {
      final soon = walk.copyWith(start: today.addDays(2));
      final id = await store.add(soon);
      await store.save(
        id,
        soon.copyWith(start: today.addDays(5)),
        today: today,
      );
      final version = await db.select(db.routineVersions).getSingle();
      expect(version.fromDay, '2027-01-31');
    });

    test("today's logs follow their time", () async {
      final id = await store.add(
        walk.copyWith(slots: const [morning, evening]),
      );
      await log.add(
        (routineId: id, day: today, slot: 1),
        const [NewLog.done()],
      );
      await store.save(id, walk.copyWith(slots: const [evening]), today: today);
      expect((await result(id, today)).slots.single.status, DayStatus.done);

      // The morning was never done, so it opens again when it comes back.
      await store.save(
        id,
        walk.copyWith(slots: const [morning, evening]),
        today: today,
      );
      expect(
        [for (final slot in (await result(id, today)).slots) slot.status],
        [DayStatus.open, DayStatus.done],
      );
    });

    test('a log of a time that is gone does not count for another', () async {
      final id = await store.add(
        walk.copyWith(slots: const [morning, evening]),
      );
      await log.add(
        (routineId: id, day: today, slot: 0),
        const [NewLog.done()],
      );
      await store.save(id, walk.copyWith(slots: const [evening]), today: today);
      expect((await result(id, today)).slots.single.status, DayStatus.open);
      // Nothing was deleted.
      final actions = [
        for (final e in await db.select(db.events).get()) e.action,
      ];
      expect(actions, ['done', 'void']);
    });
  });
}
