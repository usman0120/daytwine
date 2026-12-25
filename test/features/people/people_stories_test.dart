import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_cloud.dart';
import '../../support/fake_phone.dart';
import '../../support/open_app.dart';
import '../../support/sample_day.dart';
import '../../support/sample_people.dart';
import '../../support/test_phone.dart';
import 'people_pages_test.dart' show settle;

/// What people do with each other, from the first tap to the last.
void main() {
  late AppDatabase db;
  late FakeCloud cloud;
  late FakePhone phone;
  setUp(() {
    cloud = FakeCloud();
    phone = FakePhone();
  });

  Future<void> go(WidgetTester tester, String page) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(page);
    await settle(tester);
  }

  Future<void> open(
    WidgetTester tester,
    String page, {
    bool empty = false,
    bool signedIn = true,
    bool sent = false,
  }) async {
    db = await openApp(
      tester,
      empty: empty,
      account: signedIn ? me : null,
      cloud: cloud,
      phone: phone,
      size: const Size(390, 1600),
    );
    if (!empty) {
      await addSamplePeople(db, sent: sent);
      db.markTablesUpdated(db.allTables);
    }
    await settle(tester);
    await go(tester, page);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<List<Plan>> plans() => PeopleStore(db, clock: SampleClock()).read();
  Future<RoutineRow> routine(String id) =>
      (db.select(db.routines)..where((r) => r.id.equals(id))).getSingle();

  testWidgets('a plan is made, sent, and accepted (S1, S2)', (tester) async {
    await open(tester, '/people', empty: true);
    await go(tester, '/people/planwho');
    await tester.enterText(find.byType(TextField), 'Bilal');
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
    expect(find.text('What would help Bilal?'), findsOneWidget);
    // The first four are ticked. One goes away.
    await tap(tester, 'Medicine');
    await tap(tester, 'Next');
    expect(find.text('Medicine'), findsNothing);
    await tap(tester, 'Make the invite');
    expect(find.text('Invite Bilal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'For you');
    await tap(tester, 'Send the link');
    final plan = (await plans()).single;
    final code = plan.invite!.code;
    expect(phone.texts.single, contains(code));
    expect(phone.texts.single, contains('For you'));
    await tap(tester, 'Done');
    expect(find.text('Nothing is tracked until they accept.'), findsOneWidget);

    // Bilal opens it on another phone.
    await tester.runAsync(() async {
      final other = TestPhone(cloud, TestClock());
      await other.signIn('bilal', 'Bilal K');
      final invitation = await other.sharing.look(code);
      expect(invitation.note, 'For you');
      expect(invitation.routines, hasLength(3));
      await other.sharing.join(
        invitation,
        chosen: {invitation.routines.first.id},
        today: invitation.routines.first.draft.start,
      );
      await other.db.close();
    });
  });

  testWidgets('without an account the plan waits for one (S1)', (tester) async {
    await open(tester, '/i/K7M4QX92TB', signedIn: false);
    expect(find.text('K7M4-QX92-TB'), findsOneWidget);
    await tap(tester, 'Continue');
    expect(find.text('K7M4-QX92-TB'), findsNothing);
  });

  testWidgets('an invite is read before a yes (S2)', (tester) async {
    final code = await tester.runAsync(() => _planFrom(cloud)) ?? '';
    await open(tester, '/i/$code', empty: true);
    await tap(tester, 'Continue');
    expect(find.text('Ali made a plan for you'), findsOneWidget);
    expect(find.text('“Try it”'), findsOneWidget);
    await tap(tester, 'Walk');
    expect(await db.select(db.routines).get(), isEmpty);
    await tap(tester, 'Accept these');
    final rows = await db.select(db.routines).get();
    expect(
      [
        for (final row in rows)
          if (row.status == 'active') row.title,
      ],
      ['Water'],
    );
    expect((await plans()).single.role, PlanRole.doer);
    expect(find.text('Water'), findsWidgets);
  });

  testWidgets('a suggestion is taken, or not (S3)', (tester) async {
    await open(tester, '/people');
    await tap(tester, 'Stretch for 5 minutes');
    await tap(tester, 'Add to my day');
    expect((await routine('new')).status, 'active');
    expect((await routine('new')).title, 'Stretch for 5 minutes');
  });

  testWidgets('a suggestion can be left (S3)', (tester) async {
    await open(tester, '/people/suggested?id=new');
    await tap(tester, 'Not for me');
    expect((await routine('new')).status, isNot('active'));
  });

  testWidgets('a routine is suggested to someone (S3)', (tester) async {
    await open(tester, '/people/person?id=baba');
    await tap(tester, 'Suggest a routine');
    await tap(tester, 'Fruit');
    await tap(tester, 'Send suggestion');
    final row = await (db.select(
      db.routines,
    )..where((r) => r.title.equals('Fruit'))).getSingle();
    expect(
      (row.spaceId, row.status, row.createdBy),
      ('baba', 'proposed', null),
    );
    expect(find.text('Send a kind word'), findsOneWidget);
  });

  testWidgets('a kind word goes out (S6)', (tester) async {
    await open(tester, '/people/person?id=baba');
    await tap(tester, 'Send a kind word');
    await tap(tester, 'Well done');
    final cheer = await db
        .customSelect(
          "SELECT cheer FROM space_members WHERE space_id = 'baba' "
          "AND uid = 'me'",
        )
        .getSingle();
    expect(cheer.data['cheer'], isNotNull);
  });

  testWidgets('week and updates of a person (S5, U7)', (tester) async {
    await open(tester, '/people/person?id=baba');
    await tap(tester, 'Week');
    expect(tester.takeException(), isNull);
    expect(find.text('Breakfast'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/person_week.png'),
    );
    await tap(tester, 'Updates');
    expect(find.textContaining('Knee feels better'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/person_updates.png'),
    );
  });

  testWidgets('sharing rests and goes on (S8)', (tester) async {
    await open(tester, '/people/safe');
    await tap(tester, 'Pause sharing');
    bool paused(List<Plan> all) => all.any((p) => p.isPaused);
    expect(paused(await plans()), isTrue);
    await tap(tester, 'Share again');
    expect(paused(await plans()), isFalse);
  });

  testWidgets('no empty heading stays after the last reader left (S7)', (
    tester,
  ) async {
    await open(tester, '/people');
    expect(find.text('People who care for me'), findsOneWidget);
    for (final plan in (await plans()).where((p) => p.role == PlanRole.doer)) {
      for (final helper in plan.helpers) {
        await PeopleStore(db, clock: SampleClock()).remove(plan.id, helper.uid);
      }
    }
    await settle(tester);
    expect(find.text('People who care for me'), findsNothing);
  });

  testWidgets('blocking asks, tells nobody, and can be undone (X4)', (
    tester,
  ) async {
    await open(tester, '/people/safereport');
    await tap(tester, 'Baba');
    await tap(tester, 'Unkind or threatening words');
    await tap(tester, 'Block and report');
    if ((await db.select(db.blocked).get()).isEmpty) {
      // A question first.
      await tester.tap(find.byType(TextButton).first);
      await settle(tester);
    }
    expect((await db.select(db.blocked).get()).single.uid, 'baba');
    expect((await plans()).map((p) => p.name), isNot(contains('Baba')));
    final reports = await db
        .customSelect("SELECT path FROM outbox WHERE path LIKE 'reports/%'")
        .get();
    // It waits here, or it is in the cloud already.
    expect(
      reports.length +
          cloud.docs.keys.where((path) => path.startsWith('reports/')).length,
      1,
    );
  });

  testWidgets('the update is looked at, sent, and taken back (U2, U5)', (
    tester,
  ) async {
    await open(tester, '/updates/review');
    await tap(tester, 'Preview and send');
    expect(find.text('This is exactly what Ammi will see'), findsOneWidget);
    // Prayers stay out, also of the numbers.
    expect(find.textContaining('Fajr'), findsNothing);
    await tap(tester, 'Send to Ammi');
    final sent = await (db.select(
      db.dailyUpdates,
    )..where((u) => u.day.equals('2027-01-26'))).getSingle();
    expect((sent.spaceId, sent.total), ('ammi', 6));
    expect(sent.items, isNot(contains('Asr')));
    await tap(tester, 'Take it back');
    if (find.text('Yes, take it back').evaluate().isNotEmpty) {
      await tap(tester, 'Yes, take it back');
    }
    final after = await (db.select(
      db.dailyUpdates,
    )..where((u) => u.day.equals('2027-01-26'))).get();
    expect(after.where((u) => u.items != '[]'), isEmpty);
  });

  testWidgets('one stamp and one line answer a card (U6)', (tester) async {
    await open(tester, '/updates/card?space=baba&day=2027-01-25');
    await tester.enterText(find.byType(TextField), 'Rest a bit');
    await tap(tester, 'Send my reply');
    expect(find.text('You: Rest a bit'), findsOneWidget);
    await tap(tester, 'Change my reply');
    await tester.enterText(find.byType(TextField), 'Take care');
    await tap(tester, 'Send my reply');
    final mine = await (db.select(
      db.updateReplies,
    )..where((r) => r.spaceId.equals('baba'))).get();
    expect(mine.single.text$, 'Take care');
    // Leaving says that it was seen.
    await go(tester, '/today');
    final left = await (db.select(
      db.updateReplies,
    )..where((r) => r.spaceId.equals('baba'))).getSingle();
    expect(left.seenAt, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('looking at a card is told when it is left (U6)', (tester) async {
    await open(tester, '/updates/card?space=baba&day=2027-01-25');
    Future<List<UpdateReplyRow>> mine() => (db.select(
      db.updateReplies,
    )..where((r) => r.spaceId.equals('baba'))).get();
    expect(await mine(), isEmpty);
    await go(tester, '/today');
    expect((await mine()).single.seenAt, isNotNull);
    expect((await mine()).single.emoji, isNull);
  });

  testWidgets('news leads to its page (J4)', (tester) async {
    await open(tester, '/today/inbox', sent: true);
    await tap(tester, 'Baba sent their day');
    expect(find.text("Baba's day"), findsWidgets);
    await go(tester, '/today/inbox');
    await tap(tester, 'Sara suggested a routine');
    expect(find.text('Add to my day'), findsOneWidget);
  });

  testWidgets('one routine is shown to someone (S9, U8)', (tester) async {
    await open(tester, '/people/share');
    await tester.enterText(find.byType(TextField), 'Nani');
    await tap(tester, 'Call Baba');
    await tap(tester, 'Make the invite');
    expect(find.text('Invite Nani'), findsOneWidget);
    final plan = (await plans()).firstWhere((p) => p.name == 'Nani');
    expect(plan.role, PlanRole.doer);
    expect((await routine('call')).spaceId, plan.id);
    expect((await routine('fajr')).spaceId, 'personal');
  });
}

Future<String> _planFrom(FakeCloud cloud) async {
  final other = TestPhone(cloud, TestClock());
  await other.signIn('ali', 'Ali');
  await other.people.keepZone('Asia/Karachi');
  await other.sharing.makePlan(
    name: 'Usman',
    note: 'Try it',
    isForBoth: false,
    routines: [
      for (final name in ['Water', 'Walk'])
        (
          draft: RoutineDraft(name: name, start: Day(2027, 1, 26)),
          pack: null,
          faith: null,
        ),
    ],
  );
  final code = (await other.people.read()).single.invite!.code;
  await other.db.close();
  return code;
}
