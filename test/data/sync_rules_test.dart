import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../support/emulator_cloud.dart';
import '../support/test_phone.dart';

/// What the app sends must be what the rules allow. It needs the emulator:
/// `npm run sync` in `firebase/`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = Day(2027, 1, 26);
  final skip = EmulatorCloud.host == null ? 'needs the emulator' : null;

  setUp(() async {
    if (skip == null) await EmulatorCloud.prepare();
  });

  test("everything of one's own goes up and comes back", () async {
    final clock = TestClock();
    final a = TestPhone(EmulatorCloud('sara'), clock);
    final b = TestPhone(EmulatorCloud('sara'), clock);
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final id = await a.routines.add(
      RoutineDraft(
        name: 'Study',
        kind: TrackingKind.timer,
        start: today.addDays(-3),
      ).copyWith(reminder: () => const DraftReminder(minutes: 480)),
    );
    await a.routines.add(
      RoutineDraft(
        name: 'Morning',
        kind: TrackingKind.steps,
        start: today,
        steps: const [(id: 'a', title: 'Wash')],
      ),
    );
    await a.log.add(
      (routineId: id, day: today, slot: 0),
      const [NewLog.done(amount: 12.5)],
    );
    await a.log.excuse((
      routineId: id,
      day: today.addDays(-1),
      slot: 0,
    ), reason: Reason(kind: ReasonKind.unwell, words: 'Fever'));
    await GoalStore(a.db)
        .save(routineId: id, amount: 600, from: today, to: today.addDays(20));
    await PauseStore(a.db).start(today: today, reason: PauseReason.travel);
    await DayNoteStore(a.db, clock: clock).finish(today, mood: 4, note: 'Good');
    await PrayerStore(a.db).change((s) => s);
    await a.signIn();
    expect(await a.sync.run(), SyncOutcome.done);
    expect(
      await a.db.select(a.db.outbox).get(),
      isEmpty,
      reason: EmulatorCloud.lastError,
    );
    await b.signIn();
    expect(await b.sync.run(), SyncOutcome.done);
    expect(await b.content(), await a.content());

    // A change of an existing document is a different rule.
    await GoalStore(b.db)
        .delete((await b.db.select(b.db.goals).get()).first.id);
    await b.log.takeOff((routineId: id, day: today, slot: 0), 1);
    await b.routines.archive(id, today: today);
    await b.sync.run();
    expect(
      await b.db.select(b.db.outbox).get(),
      isEmpty,
      reason: EmulatorCloud.lastError,
    );
    await a.sync.run();
    expect(await a.content(), await b.content());

    await a.sync.deleteAll('sara');
    expect(await EmulatorCloud('sara').read('users/sara'), isNull);
    expect(await EmulatorCloud('sara').read('spaces/p_sara'), isNull);
    for (final part in ['days', 'routines']) {
      expect(await EmulatorCloud.count('spaces/p_sara/$part'), 0);
    }
  }, skip: skip);
}
