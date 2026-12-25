import 'package:daytwine/data/database/app_database.dart' show RoutineRow;
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../support/emulator_cloud.dart';
import '../support/fake_cloud.dart';
import '../support/person_cloud.dart';
import '../support/test_phone.dart';

/// The same stories run against a cloud in memory, and against the real rules
/// when the emulator runs (`FIRESTORE_EMULATOR_HOST`).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (EmulatorCloud.host == null) {
    final all = <FakeCloud>[];
    _stories(
      prepare: () async => all
        ..clear()
        ..add(FakeCloud()),
      cloudOf: (uid) => PersonCloud(all.single, uid),
      clockOf: TestClock.new,
      fake: () => all.single,
    );
  } else {
    _stories(
      prepare: EmulatorCloud.prepare,
      cloudOf: EmulatorCloud.new,
      // The rules compare with the real time.
      clockOf: () => TestClock()..now = DateTime.now().toUtc(),
      fake: () => null,
    );
  }
}

void _stories({
  required Future<void> Function() prepare,
  required Cloud Function(String uid) cloudOf,
  required TestClock Function() clockOf,
  required FakeCloud? Function() fake,
}) {
  late TestClock clock;
  late Day today;
  final open = <TestPhone>[];

  setUp(() async {
    await prepare();
    clock = clockOf();
    today = Day(clock.now.year, clock.now.month, clock.now.day);
  });
  tearDown(() async {
    for (final phone in open) {
      await phone.db.close();
    }
    open.clear();
  });

  Future<TestPhone> phone(String uid, String name) async {
    final phone = TestPhone(cloudOf(uid), clock);
    open.add(phone);
    await phone.signIn(uid, name);
    await phone.people.keepZone('Asia/Karachi');
    return phone;
  }

  RoutineDraft draft(String name, {TrackingKind kind = TrackingKind.tick}) =>
      RoutineDraft(name: name, kind: kind, start: today);
  PlannedRoutine planned(String name) =>
      (draft: draft(name), pack: null, faith: null);

  Future<Plan> planOf(TestPhone phone, [PlanRole? role]) async =>
      (await phone.people.read()).firstWhere(
        (p) => role == null || p.role == role,
      );
  Future<List<RoutineRow>> rows(TestPhone phone, String space) async => [
    for (final row in await phone.db.select(phone.db.routines).get())
      if (row.spaceId == space) row,
  ];
  Future<List<InboxKind>> news(TestPhone phone) async => [
    for (final row in await phone.db.select(phone.db.inbox).get())
      InboxKind.values.byName(row.kind),
  ];
  Future<List<RoutineDays>> theirs(TestPhone phone, String space) =>
      readRoutineDays(
        phone.db,
        space: space,
        from: today.addDays(-6),
        to: today,
        today: today,
        knownBefore: today,
      );
  Future<void> syncAll(List<TestPhone> phones) async {
    for (final phone in phones) {
      expect(await phone.sync.run(force: true), SyncOutcome.done);
      expect(
        [
          for (final row in await phone.db.select(phone.db.outbox).get())
            if (row.lastError != null) '${row.path}: ${row.lastError}',
        ],
        isEmpty,
        reason: EmulatorCloud.lastError,
      );
    }
  }

  /// Ali makes a plan for Sara, and she takes the first [count] of it.
  Future<(TestPhone, TestPhone, String)> together({
    int count = 2,
    bool isForBoth = false,
  }) async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    final space = await ali.sharing.makePlan(
      name: 'Sara',
      note: 'Try it with me?',
      isForBoth: isForBoth,
      routines: [planned('Water'), planned('Walk'), planned('Read')],
    );
    final code = (await planOf(ali, PlanRole.helper)).invite!.code;
    final invitation = await sara.sharing.look(code);
    await sara.sharing.join(
      invitation,
      chosen: {for (final r in invitation.routines.take(count)) r.id},
      today: today,
    );
    await syncAll([sara, ali]);
    return (ali, sara, space);
  }

  test('an invite shows everything, and nothing starts before', () async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    final space = await ali.sharing.makePlan(
      name: 'Sara',
      note: 'Try it with me?',
      isForBoth: false,
      routines: [planned('Water'), planned('Walk')],
    );
    final plan = await planOf(ali);
    expect((plan.id, plan.isWaiting, plan.name), (space, true, 'Sara'));
    expect((await rows(ali, space)).map((r) => r.status), [
      'proposed',
      'proposed',
    ]);
    final invitation = await sara.sharing.look(plan.invite!.code);
    expect(invitation.from, 'Ali');
    expect(invitation.to, 'Sara');
    expect(invitation.note, 'Try it with me?');
    expect(invitation.zone, 'Asia/Karachi');
    expect(invitation.routines.map((r) => r.title), ['Water', 'Walk']);
    expect(invitation.routines.first.draft.repeat.encode(), 'daily');
    expect(await sara.people.read(), isEmpty);
    expect(await readRoutineDays(sara.db, to: today, today: today), isEmpty);
  });

  test('accepted routines start, and the others go away', () async {
    final (ali, sara, space) = await together();
    expect((await rows(sara, space)).map((r) => (r.title, r.status)), [
      ('Water', 'active'),
      ('Walk', 'active'),
      ('Read', 'archived'),
    ]);
    expect((await rows(ali, space)).map((r) => r.status), [
      'active',
      'active',
      'archived',
    ]);
    final hers = await planOf(sara);
    expect(hers.role, PlanRole.doer);
    expect(hers.helpers.single.name, 'Ali');
    final his = await planOf(ali);
    // He keeps the name he gave her.
    expect(
      (his.name, his.isWaiting, his.zone),
      ('Sara', false, 'Asia/Karachi'),
    );
    expect(his.invite, isNull);
    expect(await news(ali), [InboxKind.joined]);
    expect(await news(sara), isEmpty);
  });

  test('an invite works once', () async {
    final (_, _, _) = await together();
    final eve = await phone('eve', 'Eve');
    final code = fake()?.docs.keys
        .firstWhere((p) => p.startsWith('invites/'))
        .split('/')
        .last;
    if (code == null) return;
    await expectLater(
      eve.sharing.look(code),
      throwsA(
        isA<ShareException>().having(
          (e) => e.problem,
          'problem',
          ShareProblem.used,
        ),
      ),
    );
  });

  test('an invite ends, and a wrong or own code says so', () async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: false,
      routines: [planned('Water')],
    );
    final code = (await planOf(ali)).invite!.code;
    Matcher fails(ShareProblem problem) =>
        throwsA(isA<ShareException>().having((e) => e.problem, 'p', problem));
    await expectLater(ali.sharing.look(code), fails(ShareProblem.own));
    await expectLater(
      sara.sharing.look('ABCDEFGHJK'),
      fails(ShareProblem.unknown),
    );
    clock.now = clock.now.add(const Duration(days: 7));
    await expectLater(sara.sharing.look(code), fails(ShareProblem.used));
  });

  test('a cancelled invite takes the plan away', () async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    final space = await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: false,
      routines: [planned('Water')],
    );
    final code = (await planOf(ali)).invite!.code;
    await ali.sharing.cancel(space);
    expect(await ali.people.read(), isEmpty);
    await expectLater(sara.sharing.look(code), throwsA(isA<ShareException>()));
    await syncAll([ali]);
    expect(await ali.people.read(), isEmpty);
  });

  test('the words of an invite can change, and the link stays', () async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    final space = await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: false,
      routines: [planned('Water')],
    );
    final code = (await planOf(ali)).invite!.code;
    await ali.routines.add(draft('Fruit'), space: space, isProposed: true);
    await ali.sharing.renewInvite(space, note: 'For your knee');
    final seen = await sara.sharing.look(code);
    expect(seen.note, 'For your knee');
    expect(seen.routines.map((r) => r.title), ['Water', 'Fruit']);
  });

  test('a helper sees what was done, when, and no reason', () async {
    final (ali, sara, space) = await together();
    final own = await sara.routines.add(draft('Secret'));
    final [water, walk, ...] = await rows(sara, space);
    await sara.log.add(
      (routineId: water.id, day: today, slot: 0),
      const [NewLog.done()],
    );
    await sara.log.excuse((
      routineId: walk.id,
      day: today,
      slot: 0,
    ), reason: Reason(kind: ReasonKind.unwell, words: 'Fever'));
    await sara.log.add(
      (routineId: own, day: today, slot: 0),
      const [NewLog.done()],
    );
    await syncAll([sara, ali]);
    final seen = {for (final r in await theirs(ali, space)) r.title: r};
    expect(seen.keys, containsAll(['Water', 'Walk']));
    expect(seen.keys, isNot(contains('Secret')));
    expect(seen['Water']!.judge.resultOn(today).status, DayStatus.done);
    expect(seen['Water']!.judge.resultOn(today).slots.single.doneAt, isNotNull);
    expect(seen['Walk']!.judge.resultOn(today).status, DayStatus.excused);
    expect((await planOf(ali)).syncedAt, isNotNull);
    final everything =
        '${fake()?.docs.values.where((d) => d.path.startsWith('spaces/$space'))}';
    expect(everything, isNot(contains('Fever')));
    expect(everything, isNot(contains('unwell')));
    expect(everything, isNot(contains('Secret')));
    // His own day has none of it.
    expect(await readRoutineDays(ali.db, to: today, today: today), isEmpty);
  });

  test('a later suggestion waits for a yes (S3)', () async {
    final (ali, sara, space) = await together();
    await ali.routines.add(
      draft('Stretch'),
      space: space,
      isProposed: true,
      why: 'It may help your knee',
    );
    await syncAll([ali, sara]);
    expect(await news(sara), contains(InboxKind.suggestion));
    final idea = (await rows(
      sara,
      space,
    )).firstWhere((r) => r.title == 'Stretch');
    expect(
      (idea.status, idea.why, idea.createdBy),
      ('proposed', 'It may help your knee', 'ali'),
    );
    expect(
      (await readRoutineDays(
        sara.db,
        to: today,
        today: today,
      )).map((r) => r.title),
      isNot(contains('Stretch')),
    );
    await sara.routines.accept(
      idea.id,
      today: today,
      draft: draft('Stretch 3 minutes'),
    );
    await syncAll([sara, ali]);
    expect(
      (await rows(ali, space)).firstWhere((r) => r.id == idea.id).title,
      'Stretch 3 minutes',
    );
  });

  test('a helper changes a routine, and the doer changes it back', () async {
    final (ali, sara, space) = await together();
    final water = (await rows(ali, space)).first;
    final slot = (routineId: water.id, day: today, slot: 0);
    await sara.log.add(slot, const [NewLog.done()]);
    await ali.routines.saveForOther(
      water.id,
      draft('Water').copyWith(name: 'More water', target: 1),
      theirToday: today,
    );
    await syncAll([ali, sara]);
    var now = (await rows(sara, space)).first;
    expect((now.title, now.changedBy), ('More water', 'ali'));
    expect(await news(sara), contains(InboxKind.changed));
    await sara.routines.changeBack(water.id);
    await syncAll([sara, ali]);
    now = (await rows(ali, space)).first;
    expect(now.title, 'Water');
    expect((await rows(sara, space)).first.changedBy, isNull);
  });

  test('sharing can rest, and goes on later', () async {
    final (ali, sara, space) = await together();
    final water = (await rows(sara, space)).first.id;
    await sara.people.setPaused(space, isOn: true);
    await sara.log.add(
      (routineId: water, day: today, slot: 0),
      const [NewLog.done()],
    );
    await syncAll([sara, ali]);
    expect((await planOf(ali)).isPaused, isTrue);
    expect(await ali.db.select(ali.db.events).get(), isEmpty);
    await sara.people.setPaused(space, isOn: false);
    await syncAll([sara, ali]);
    expect(await ali.db.select(ali.db.events).get(), hasLength(1));
  });

  test('a removed helper loses the plan, without a reason', () async {
    final (ali, sara, space) = await together();
    await sara.people.remove(space, 'ali');
    expect((await planOf(sara)).helpers, isEmpty);
    await syncAll([sara, ali]);
    expect(await ali.people.read(), isEmpty);
    expect(await rows(ali, space), isEmpty);
    // Her routines go on.
    expect(
      await readRoutineDays(sara.db, to: today, today: today),
      hasLength(2),
    );
  });

  test('a helper leaves, and the doer keeps everything', () async {
    final (ali, sara, space) = await together();
    await ali.people.leave(space);
    expect(await ali.people.read(), isEmpty);
    await syncAll([ali, sara]);
    expect((await planOf(sara)).helpers, isEmpty);
    expect((await rows(sara, space)).first.status, 'active');
    // It does not come back.
    await syncAll([ali]);
    expect(await ali.people.read(), isEmpty);
  });

  test('both of us: one invite, and each sees the other (S12)', () async {
    final (ali, sara, _) = await together(isForBoth: true, count: 3);
    for (final phone in [ali, sara]) {
      expect((await phone.people.read()).map((p) => p.role).toSet(), {
        PlanRole.doer,
        PlanRole.helper,
      });
    }
    final mine = await readRoutineDays(ali.db, to: today, today: today);
    expect(mine.map((r) => r.title), ['Water', 'Walk', 'Read']);
    await ali.log.add(
      (routineId: mine.first.id, day: today, slot: 0),
      const [NewLog.done()],
    );
    await syncAll([ali, sara]);
    final his = await planOf(sara, PlanRole.helper);
    expect(his.name, 'Ali');
    expect(
      (await theirs(sara, his.id)).first.judge.resultOn(today).status,
      DayStatus.done,
    );
    // Leaving ends both ways.
    await sara.people.leave(his.id);
    await syncAll([sara, ali, ali]);
    expect(
      (await ali.people.read()).where((p) => p.members.isNotEmpty),
      isEmpty,
    );
  });

  test('a waiting plan for both changes on both sides (S11, S12)', () async {
    final ali = await phone('ali', 'Ali');
    final space = await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: true,
      routines: [planned('Water'), planned('Walk')],
    );
    final own = (await planOf(ali, PlanRole.helper)).pairId!;
    final code = (await planOf(ali, PlanRole.helper)).invite!.code;
    final water = (await rows(
      ali,
      space,
    )).firstWhere((r) => r.title == 'Water');
    await ali.sharing.changePlan(space, [
      (
        id: water.id,
        routine: (
          draft: draft('Water').copyWith(name: 'More water'),
          pack: null,
          faith: null,
        ),
      ),
      (id: null, routine: planned('Read')),
    ], today: today);
    List<String> open(List<RoutineRow> rows) => [
      for (final row in rows)
        if (row.status != 'archived') row.title,
    ];
    expect(open(await rows(ali, space)), ['More water', 'Read']);
    expect(open(await rows(ali, own)), ['More water', 'Read']);
    // The link that was sent shows the new plan.
    final sara = await phone('sara', 'Sara');
    expect((await sara.sharing.look(code)).routines.map((r) => r.title), [
      'More water',
      'Read',
    ]);
  });

  test('someone gets only the daily update (U8)', () async {
    final sara = await phone('sara', 'Sara K');
    final mum = await phone('mum', 'Mum');
    final id = await sara.routines.add(draft('Water'));
    await sara.routines.add(draft('Walk'));
    await sara.log.add(
      (routineId: id, day: today, slot: 0),
      const [NewLog.done()],
    );
    final space = await sara.sharing.makeWatchers(
      name: 'Ammi',
      routines: [],
      today: today,
    );
    final invitation = await mum.sharing.look(
      (await planOf(sara)).invite!.code,
    );
    expect(invitation.role, PlanRole.helper);
    expect(invitation.routines, isEmpty);
    await mum.sharing.join(invitation, chosen: {}, today: today);
    await syncAll([sara]);
    expect((await planOf(sara)).helpers.single.name, 'Ammi');
    expect((await planOf(mum)).name, 'Sara K');

    await DayNoteStore(
      sara.db,
      clock: clock,
    ).finish(today, mood: 4, note: 'Knee feels better');
    final card = await sara.updates.build(
      today,
      today: today,
      choices: const CardChoices(),
    );
    await sara.updates.send(today, card, spaces: [space]);
    await syncAll([mum, sara, mum]);
    final got = (await mum.updates.watch().first).single;
    expect(got.card, card);
    expect((got.card.done, got.card.total), (1, 2));
    expect(got.isMine, isFalse);
    expect(got.sentAt, isNotNull);
    expect(await mum.db.select(mum.db.routines).get(), isEmpty);
    expect(await news(mum), [InboxKind.update]);

    // One reply. A second one takes its place.
    await mum.updates.reply(space, today, emoji: '🌹', words: 'Rest well');
    await syncAll([mum, sara]);
    await mum.updates.reply(space, today, emoji: '👏', words: '');
    await syncAll([mum, sara]);
    final mine = (await sara.updates.watch().first).single;
    expect(mine.replies, hasLength(1));
    expect((mine.replies.single.emoji, mine.replies.single.words), ('👏', ''));
    expect(mine.replies.single.seenAt, isNotNull);
    expect(await news(sara), contains(InboxKind.reply));

    // A correction keeps the reply and the first time.
    await DayNoteStore(sara.db, clock: clock).finish(today, mood: 5, note: '');
    await sara.updates.send(
      today,
      await sara.updates.build(
        today,
        today: today,
        choices: const CardChoices(),
      ),
      spaces: [space],
    );
    await syncAll([sara, mum]);
    final changed = (await mum.updates.watch().first).single;
    expect((changed.card.mood, changed.card.note), (5, ''));
    expect(changed.replies.single.emoji, '👏');
    expect(
      changed.sentAt!.difference(got.sentAt!).inSeconds.abs(),
      lessThan(2),
    );

    // Taken back, it is gone everywhere.
    await sara.updates.takeBack(space, today);
    await syncAll([sara, mum]);
    expect(await mum.updates.watch().first, isEmpty);
    expect(await sara.updates.watch().first, isEmpty);
    expect(await news(mum), isEmpty);
  });

  test('a kind word replaces the last one (S6)', () async {
    final (ali, sara, space) = await together();
    await ali.people.cheer(space, const KindWord(0, KindPhrase.wellDone));
    await syncAll([ali, sara]);
    await ali.people.cheer(space, const KindWord(5, KindPhrase.thinkingOfYou));
    await syncAll([ali, sara]);
    expect(
      (await planOf(sara)).helpers.single.word,
      const KindWord(5, KindPhrase.thinkingOfYou),
    );
    expect((await news(sara)).where((k) => k == InboxKind.cheer), hasLength(1));
  });

  test('a pause shares its dates and no reason', () async {
    final (ali, sara, space) = await together();
    final pauses = PauseStore(sara.db);
    await pauses.start(today: today, days: 3, reason: PauseReason.illness);
    await syncAll([sara, ali]);
    expect(
      (await theirs(ali, space)).first.judge.resultOn(today).status,
      DayStatus.paused,
    );
    final row = (await ali.db.select(ali.db.pauses).get()).single;
    expect((row.spaceId, row.reason), (space, null));
    await pauses.end(today: today);
    await syncAll([sara, ali]);
    expect(await ali.db.select(ali.db.pauses).get(), isEmpty);
  });

  test('one own routine is shared from today, and taken out again', () async {
    final (ali, sara, space) = await together();
    final id = await sara.routines.add(
      draft('Study').copyWith(start: today.addDays(-30)),
    );
    final before = today.addDays(-2);
    await sara.log.add(
      (routineId: id, day: before, slot: 0),
      const [NewLog.done()],
    );
    await syncAll([sara]);
    await sara.routines.moveTo(id, space, today: today);
    await sara.log.add(
      (routineId: id, day: today, slot: 0),
      const [NewLog.done()],
    );
    await syncAll([sara, ali]);
    final seen = (await theirs(
      ali,
      space,
    )).firstWhere((r) => r.title == 'Study');
    expect(seen.judge.resultOn(today).status, DayStatus.done);
    // The days before are not his to know.
    expect(seen.judge.resultOn(before).status, DayStatus.notDue);

    // Another phone of hers has the whole history.
    final other = await phone('sara', 'Sara K');
    await syncAll([other]);
    Future<DayJudge> judge(TestPhone phone) async => (await readRoutineDays(
      phone.db,
      only: id,
      to: today,
      today: today,
    )).single.judge;
    expect((await judge(other)).resultOn(before).status, DayStatus.done);
    expect((await judge(other)).resultOn(today).status, DayStatus.done);

    final own = (await sara.db.select(sara.db.spaces).get())
        .firstWhere((s) => s.type == 'personal')
        .id;
    await sara.routines.moveTo(id, own, today: today);
    await syncAll([sara, ali, other]);
    expect(
      (await theirs(ali, space)).map((r) => r.title),
      isNot(contains('Study')),
    );
    expect((await judge(other)).resultOn(before).status, DayStatus.done);
    expect((await judge(other)).resultOn(today).status, DayStatus.done);
    expect(await other.content(), await sara.content());
  });

  test('blocking ends everything, also what comes later (X4)', () async {
    final (ali, sara, space) = await together(isForBoth: true);
    await sara.people.block('ali', 'Ali');
    await sara.people.report(
      about: 'ali',
      space: space,
      reason: ReportReason.pressure,
      words: 'He asks every hour',
    );
    expect(
      (await sara.people.read()).where((p) => p.members.isNotEmpty),
      isEmpty,
    );
    await syncAll([sara, ali]);
    expect(
      (await ali.people.read()).where((p) => p.members.isNotEmpty),
      isEmpty,
    );
    await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: false,
      routines: [planned('Water')],
    );
    final code = (await ali.people.read())
        .firstWhere((p) => p.isWaiting)
        .invite!
        .code;
    await expectLater(sara.sharing.look(code), throwsA(isA<ShareException>()));
  });

  test('deleting the account leaves the people one helps alone', () async {
    final (ali, sara, space) = await together();
    await ali.sync.alone(() => ali.sync.deleteAll('ali'));
    await syncAll([sara]);
    expect((await planOf(sara)).helpers, isEmpty);
    expect((await rows(sara, space)).first.status, 'active');
  });

  test('deleting the account takes unused invites along', () async {
    final ali = await phone('ali', 'Ali');
    await ali.sharing.makePlan(
      name: 'Sara',
      isForBoth: false,
      routines: [planned('Water')],
    );
    final cloud = cloudOf('ali');
    expect(await cloud.invitesOf('ali'), hasLength(1));
    // Made on another phone, so this one does not know it.
    await ali.db.delete(ali.db.invites).go();
    await ali.sync.alone(() => ali.sync.deleteAll('ali'));
    expect(await cloud.invitesOf('ali'), isEmpty);
  });

  test('deleting the account of the doer takes the plan along', () async {
    final (ali, sara, _) = await together();
    await sara.sync.alone(() => sara.sync.deleteAll('sara'));
    await ali.sync.run(force: true);
    expect(await ali.people.read(), isEmpty);
  });

  test('an update goes by itself once, at its time (U4)', () async {
    final (_, sara, space) = await together();
    await sara.updates.setAuto(isOn: true, today: today);
    await sara.updates.change((c) => c.copyWith(to: {space}, showFirst: true));
    Future<bool> at(int minute, {Day? day}) => sara.updates.sendIfDue(
      today: day ?? today,
      minute: minute,
      bedtime: 23 * 60,
    );
    expect(await at(21 * 60), isFalse);
    expect(await at(21 * 60 + 30), isTrue);
    expect(await at(22 * 60), isFalse);
    // The next morning, after a day when the phone was off.
    expect(await at(8 * 60, day: today.addDays(2)), isTrue);
    await sara.updates.takeBack(space, today);
    expect(await at(23 * 60), isFalse);
  });

  test('a child stays here until another parent helps (S10, S13)', () async {
    final ali = await phone('ali', 'Ali');
    final sara = await phone('sara', 'Sara K');
    final space = await ali.children.add(
      name: 'Zayd',
      confirms: true,
      routines: [draft('Tidy up')],
    );
    final routine = (await rows(ali, space)).single.id;
    final key = (routineId: routine, day: today, slot: 0);
    await ali.log.add(key, const [NewLog.done(waitsForParent: true)]);
    await ali.people.keepZone('Asia/Riyadh');
    await syncAll([ali]);
    final cloud = fake();
    expect(
      cloud == null
          ? await EmulatorCloud.count('spaces/$space/routines')
          : cloud.docs.keys.where((k) => k.startsWith('spaces/$space')).length,
      0,
    );
    expect(await planOf(ali), isA<Plan>());

    final code = await ali.sharing.shareChild(space);
    final invitation = await sara.sharing.look(code);
    expect(invitation.role, PlanRole.parent);
    await sara.sharing.join(invitation, chosen: const {}, today: today);
    await syncAll([ali, sara]);
    final plan = await planOf(sara);
    expect((plan.isChild, plan.confirms, plan.name), (true, true, 'Zayd'));
    expect(plan.parents.single.name, 'Ali');

    // It waits on both phones, and either parent confirms it.
    Future<DayStatus> status(TestPhone phone) async =>
        (await theirs(phone, space)).single.judge.resultOn(today).status;
    expect(
      (await status(ali), await status(sara)),
      (DayStatus.open, DayStatus.open),
    );
    expect(await news(sara), isNot(contains(InboxKind.changed)));
    final marks = await sara.children
        .watchMarks(space, from: today)
        .firstWhere((marks) => marks.isNotEmpty);
    expect(marks.single.isWaiting, isTrue);
    await sara.children.confirm(marks);
    await syncAll([sara, ali]);
    expect(
      (await status(ali), await status(sara)),
      (DayStatus.done, DayStatus.done),
    );

    // The second parent changes the rule, and the first one sees it.
    await sara.children.setConfirms(space, isOn: false);
    await syncAll([sara, ali]);
    expect((await planOf(ali)).confirms, isFalse);

    // One leaves, and the other keeps the profile.
    await sara.children.remove(space);
    await syncAll([sara, ali]);
    expect(await sara.people.read(), isEmpty);
    expect((await planOf(ali)).parents, isEmpty);
    expect((await rows(ali, space)).single.title, 'Tidy up');
  });
}
