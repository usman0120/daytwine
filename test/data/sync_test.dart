import 'dart:io';
import 'dart:math';

import 'package:daytwine/data/backup.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';
import '../support/test_phone.dart';

void main() {
  // Each pretend phone has its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = Day(2027, 1, 26);
  late FakeCloud cloud;
  late TestClock clock;
  final open = <TestPhone>[];

  setUp(() {
    cloud = FakeCloud();
    clock = TestClock();
  });
  tearDown(() async {
    for (final phone in open) {
      await phone.db.close();
    }
    open.clear();
  });

  TestPhone phone() {
    final phone = TestPhone(cloud, clock);
    open.add(phone);
    return phone;
  }

  RoutineDraft draft(String title, {TrackingKind kind = TrackingKind.tick}) =>
      RoutineDraft(name: title, kind: kind, start: today.addDays(-20));

  Future<int> waiting(TestPhone phone) async =>
      (await phone.db.select(phone.db.outbox).get()).length;

  test('a guest sends nothing', () async {
    final a = phone();
    await a.routines.add(draft('Walk'));
    expect(await a.sync.run(), SyncOutcome.off);
    expect((cloud.reads, cloud.writes), (0, 0));
    expect(await waiting(a), greaterThan(0));
  });

  test('a new phone gets everything back', () async {
    final a = phone();
    final id = await a.routines.add(
      draft(
        'Study',
        kind: TrackingKind.timer,
      ).copyWith(reminder: () => const DraftReminder(minutes: 480)),
    );
    final slot = (routineId: id, day: today, slot: 0);
    await a.log.add(slot, const [NewLog.done(amount: 12)]);
    await a.log.excuse((
      routineId: id,
      day: today.addDays(-1),
      slot: 0,
    ), reason: Reason(kind: ReasonKind.unwell, words: 'Fever'));
    await GoalStore(a.db)
        .save(routineId: id, amount: 600, from: today, to: today.addDays(20));
    await PauseStore(a.db).start(today: today, reason: PauseReason.travel);
    await DayNoteStore(a.db, clock: clock).finish(today, mood: 4, note: 'Good');
    await a.signIn();
    expect(await a.sync.run(), SyncOutcome.done);
    expect(await waiting(a), 0);

    final b = phone();
    await b.signIn();
    await b.sync.run();
    expect(await b.content(), await a.content());
    expect(await b.content(), contains('Fever'));
  });

  test('a new phone keeps the settings of the account', () async {
    final a = phone();
    await PrayerStore(a.db).change((s) => s.copyWith(hijriShift: 1));
    await a.signIn();
    await a.sync.run();
    final b = phone();
    await PrayerStore(b.db).change((s) => s.copyWith(hijriShift: -1));
    await b.signIn();
    await b.sync.run();
    await a.sync.run();
    expect((await PrayerStore(a.db).read()).hijriShift, 1);
    expect((await PrayerStore(b.db).read()).hijriShift, 1);
  });

  test('entries of one day go out together', () async {
    final a = phone();
    final id = await a.routines.add(draft('Water', kind: TrackingKind.count));
    await a.signIn();
    await a.sync.run();
    cloud
      ..writes = 0
      ..reads = 0;
    for (var i = 0; i < 8; i++) {
      await a.log.add(
        (routineId: id, day: today, slot: 0),
        const [NewLog.done()],
      );
    }
    await a.sync.run(pull: false);
    expect((cloud.writes, cloud.reads), (1, 0));
  });

  test('a quiet sync costs two reads', () async {
    final a = phone();
    await a.routines.add(draft('Walk'));
    await a.signIn();
    await a.sync.run();
    await a.sync.run();
    cloud
      ..writes = 0
      ..reads = 0;
    await a.sync.run();
    expect((cloud.writes, cloud.reads), (0, 2));
  });

  test('two phones tick the same thing: both entries, counted once', () async {
    final (a, b) = (phone(), phone());
    final id = await a.routines.add(draft('Walk'));
    await a.signIn();
    await b.signIn();
    await a.sync.run();
    await b.sync.run();
    final slot = (routineId: id, day: today, slot: 0);
    await a.log.replace(slot, const [NewLog.done()]);
    await b.log.replace(slot, const [NewLog.done()]);
    await a.sync.run();
    await b.sync.run();
    await a.sync.run();
    expect(await a.content(), await b.content());
    expect(await a.db.select(a.db.events).get(), hasLength(2));
  });

  test('an undo takes back only the entry it names', () async {
    final (a, b) = (phone(), phone());
    final id = await a.routines.add(draft('Water', kind: TrackingKind.count));
    final slot = (routineId: id, day: today, slot: 0);
    await a.log.add(slot, const [NewLog.done(amount: 2)]);
    await a.signIn();
    await b.signIn();
    await a.sync.run();
    await b.sync.run();
    await a.log.takeOff(slot, 2);
    await b.log.add(slot, const [NewLog.done(amount: 3)]);
    for (final phone in [a, b, a]) {
      await phone.sync.run();
    }
    final live = await liveEvents(a.db, id, today);
    expect(live.map((e) => e.amount), [3]);
    expect(await a.content(), await b.content());
  });

  test('without a connection nothing is lost, and it waits longer', () async {
    final a = phone();
    await a.routines.add(draft('Walk'));
    await a.signIn();
    cloud.problem = CloudProblem.offline;
    expect(await a.sync.run(), SyncOutcome.offline);
    cloud.problem = null;
    await a.sync.run();
    await a.routines.add(draft('Read'));
    cloud.problem = CloudProblem.offline;
    final waits = <int>[];
    for (var i = 0; i < 5; i++) {
      await a.sync.run(pull: false);
      final row = (await a.db.select(a.db.outbox).get()).first;
      waits.add(
        (row.nextTryAt - clock.now.millisecondsSinceEpoch ~/ 1000) ~/ 60,
      );
      clock.now = DateTime.fromMillisecondsSinceEpoch(
        row.nextTryAt * 1000,
        isUtc: true,
      );
    }
    expect(waits, [1, 5, 15, 60, 60]);
    cloud.problem = null;
    await a.sync.run();
    expect(await waiting(a), 0);
  });

  test('a refused change is kept, and the others still go', () async {
    final a = phone();
    await a.signIn();
    final bad = await a.routines.add(draft('Walk'));
    await a.routines.add(draft('Read'));
    cloud.refuses = (write) => write.path.endsWith('/routines/$bad');
    await a.sync.run();
    final left = await a.db.select(a.db.outbox).get();
    expect(left.map((o) => o.path), contains(endsWith('/routines/$bad')));
    expect(left.every((o) => o.lastError == 'refused'), isTrue);
    expect(
      cloud.docs.keys.where((k) => k.contains('/routines/')),
      hasLength(1),
    );
    final state = await AccountStore(a.db).watchState().first;
    expect(state.refused, greaterThan(0));
    cloud.refuses = (_) => false;
    await a.sync.run(force: true);
    expect(await waiting(a), 0);
  });

  test("this phone's own waiting change is not overwritten", () async {
    final (a, b) = (phone(), phone());
    final id = await a.routines.add(draft('Walk'));
    await a.signIn();
    await b.signIn();
    await a.sync.run();
    await b.sync.run();
    final (note, other) = (
      DayNoteStore(a.db, clock: clock),
      DayNoteStore(b.db, clock: clock),
    );
    Future<void> rename(TestPhone phone, String name) async =>
        await phone.routines.save(
          id,
          (await phone.routines.read(
            id,
            today: today,
          )).draft.copyWith(name: name),
          today: today,
        );
    await rename(a, 'Mine');
    await note.finish(today, mood: 5, note: 'Mine');
    cloud.refuses = (_) => true;
    await a.sync.run(pull: false);
    cloud.refuses = (_) => false;
    await rename(b, 'Other');
    await other.finish(today, mood: 1, note: 'Other');
    await b.sync.run();
    // Refused ones wait for a day, and reading goes on meanwhile.
    await a.sync.run();
    expect((await a.db.select(a.db.routines).get()).single.title, 'Mine');
    expect((await note.read(today)).note, 'Mine');
    await a.sync.run(force: true);
    await b.sync.run();
    expect(await a.content(), await b.content());
  });

  test('a day brings a routine that did not come before', () async {
    final a = phone();
    final b = phone();
    final id = await a.routines.add(draft('Walk'));
    await a.log.add(
      (routineId: id, day: today, slot: 0),
      const [NewLog.done()],
    );
    await a.signIn();
    await a.sync.run();
    await b.signIn();
    // It was saved just after the other phone had looked.
    final path = 'spaces/p_sara/routines/$id';
    final routine = cloud.docs.remove(path)!;
    await cloud.write(const [
      PutDoc('spaces/p_sara', {'updatedAt': ServerTime()}, merge: true),
    ]);
    final days = cloud.docs.keys.where((k) => k.contains('/days/')).toList();
    final saved = {for (final day in days) day: cloud.docs.remove(day)!};
    await b.sync.run();
    cloud.docs[path] = routine;
    cloud.docs.addAll(saved);
    await b.sync.run();
    expect(await b.db.select(b.db.events).get(), hasLength(1));
  });

  test('damaged documents are left out and stop nothing', () async {
    final a = phone();
    final id = await a.routines.add(draft('Walk'));
    await a.signIn();
    await a.sync.run();
    Future<void> put(String path, Map<String, Object?> data) => cloud.write([
      PutDoc('spaces/p_sara/$path', data),
      const PutDoc('spaces/p_sara', {'updatedAt': ServerTime()}, merge: true),
    ]);
    await put('routines/x1', {'title': 'Evil', 'kind': 'bomb'});
    await put('routines/x2', {
      'title': 'Evil',
      'kind': 'tick',
      'status': 'active',
      'versions': [
        {'f': '2027-13-40', 'p': 'daily', 'n': 1, 's': <Object?>[]},
        'nonsense',
      ],
    });
    await put('days/2027-01-25', {
      'n': 'text',
      'e': {
        'bad1': 5,
        'bad2': {'r': id, 's': 0, 'a': '?', 'n': 1, 't': 1, 'l': 1, 'o': 'app'},
        'bad3': {
          'r': 'nobody',
          's': 0,
          'a': 'd',
          'n': 1,
          't': 1,
          'l': 1,
          'o': 'app', //
        },
        'good': {'r': id, 's': 0, 'a': 'd', 'n': 1, 't': 1, 'l': 1, 'o': 'app'},
      },
    });
    await put('days/today', {'e': <String, Object?>{}});
    expect(await a.sync.run(), SyncOutcome.done);
    expect((await a.db.select(a.db.events).get()).single.id, 'good');
    expect(await a.db.select(a.db.routines).get(), hasLength(1));
  });

  test('nothing private is in the outbox', () async {
    final a = phone();
    final id = await a.routines.add(draft('Therapy'));
    await a.log.excuse((
      routineId: id,
      day: today,
      slot: 0,
    ), reason: Reason(words: 'Secret'));
    for (final row in await a.db.select(a.db.outbox).get()) {
      expect('${row.path}${row.payload}', isNot(contains('Therapy')));
      expect('${row.path}${row.payload}', isNot(contains('Secret')));
    }
  });

  group('the account', () {
    test('of another person cannot take what is on this phone', () async {
      final a = phone();
      await a.routines.add(draft('Walk'));
      await a.signIn();
      await a.sync.run();
      await leaveAccount(a.db);
      await expectLater(a.signIn('eve'), throwsA(isA<SignInException>()));
      expect(await AccountStore(a.db).read(), isNull);
      // The same person may come back, and what was done meanwhile goes out.
      await a.routines.add(draft('Read'));
      await a.signIn();
      await a.sync.run();
      expect(
        cloud.docs.keys.where((k) => k.contains('/routines/')),
        hasLength(2),
      );
    });

    test('is not in a backup file, and a restore keeps it', () async {
      final a = phone();
      await a.routines.add(draft('Walk'));
      await a.signIn();
      await a.sync.run();
      final backup = Backup(a.db, memory: 64, iterations: 1, inPlace: true);
      final file = await backup.make('long password');
      await backup.restore(file, 'long password');
      expect((await AccountStore(a.db).read())!.uid, 'sara');
      expect(await waiting(a), greaterThan(0));
      final b = phone();
      await Backup(
        b.db,
        memory: 64,
        iterations: 1,
        inPlace: true,
      ).restore(file, 'long password');
      expect(await AccountStore(b.db).read(), isNull);
      expect(await readKey(b.db, AccountStore.ownerKey), isNull);
    });
  });

  // The exit test of phase 3: two phones, random work, always the same end.
  test('two phones always end the same', () async {
    final rounds = int.parse(Platform.environment['SYNC_ROUNDS'] ?? '60');
    for (var round = 0; round < rounds; round++) {
      cloud = FakeCloud();
      clock = TestClock();
      final random = Random(round);
      final phones = [phone(), phone()];
      if (random.nextBool()) await phones[0].routines.add(draft('Before'));
      for (final phone in phones) {
        await phone.signIn();
      }
      for (var step = 0; step < 25; step++) {
        clock.now = clock.now.add(Duration(seconds: random.nextInt(600)));
        await _anything(phones[random.nextInt(2)], random, cloud, today);
      }
      cloud
        ..problem = null
        ..refuses = (_) => false;
      for (final phone in [...phones, ...phones, ...phones]) {
        await phone.sync.run(force: true);
      }
      expect(await waiting(phones[0]), 0, reason: 'round $round');
      expect(
        await phones[0].content(),
        await phones[1].content(),
        reason: 'round $round',
      );
      for (final phone in phones) {
        await phone.db.close();
        open.remove(phone);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// One random thing a person or the network may do.
Future<void> _anything(
  TestPhone phone,
  Random random,
  FakeCloud cloud,
  Day today,
) async {
  final db = phone.db;
  final routines = await (db.select(
    db.routines,
  )..where((r) => r.status.equals('active'))).get();
  if (routines.isEmpty) {
    await phone.routines.add(
      RoutineDraft(
        name: 'R${random.nextInt(1000)}',
        kind: random.nextBool() ? TrackingKind.tick : TrackingKind.count,
        start: today.addDays(-5),
      ),
    );
    return;
  }
  final id = routines[random.nextInt(routines.length)].id;
  final slot = (routineId: id, day: today.addDays(-random.nextInt(3)), slot: 0);
  switch (random.nextInt(16)) {
    case 0 || 1 || 2:
      await phone.log.add(slot, [NewLog.done(amount: 1.0 + random.nextInt(3))]);
    case 3:
      await phone.log.replace(slot, const []);
    case 4:
      await phone.log.excuse(
        slot,
        reason: Reason(kind: ReasonKind.values[random.nextInt(6)]),
      );
    case 5:
      await phone.log.takeOff(slot, 1);
    case 6:
      await phone.routines.add(
        RoutineDraft(name: 'N${random.nextInt(1000)}', start: today),
      );
    case 7:
      final saved = await phone.routines.read(id, today: today);
      await phone.routines.save(
        id,
        saved.draft.copyWith(name: 'T${random.nextInt(1000)}'),
        today: today,
      );
    case 8:
      await phone.routines.archive(id, today: today);
    case 9:
      final goals = await db.select(db.goals).get();
      if (goals.isNotEmpty && random.nextBool()) {
        await GoalStore(db).delete(goals.first.id);
      } else {
        await GoalStore(db)
            .save(routineId: id, amount: 10, from: today, to: today.addDays(9));
      }
    case 10:
      final store = PauseStore(db);
      if (random.nextBool()) {
        await store.start(today: today, reason: PauseReason.rest, days: 3);
      } else {
        await store.end(today: today);
      }
    case 11:
      await DayNoteStore(db, clock: phone.clock).finish(
        slot.day,
        mood: 1 + random.nextInt(5),
        note: 'n${random.nextInt(99)}',
      );
    case 12:
      cloud.problem = random.nextBool() ? CloudProblem.offline : null;
    case 13:
      // The background job runs while the app is open.
      await Future.wait([
        phone.sync.run(),
        phone.log.add(slot, const [NewLog.done()]),
      ]);
    case _:
      await phone.sync.run();
  }
}
