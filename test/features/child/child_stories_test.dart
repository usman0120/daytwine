import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_lock.dart';
import '../../support/open_app.dart';
import '../../support/sample_child.dart';
import '../../support/sample_day.dart';
import '../../support/sample_people.dart';
import '../people/people_pages_test.dart' show settle;

void main() {
  late AppDatabase db;
  late FakeLock lock;
  setUp(() => lock = FakeLock());

  Future<void> open(WidgetTester tester, {bool signedIn = false}) async {
    db = await openApp(
      tester,
      empty: true,
      lock: lock,
      account: signedIn ? me : null,
      size: const Size(390, 1500),
    );
  }

  Future<void> go(WidgetTester tester, String page) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(page);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
  }

  Future<Plan> child() async =>
      (await PeopleStore(db, clock: SampleClock()).read()).single;

  testWidgets('a child is added without an account (S10)', (tester) async {
    await open(tester);
    await go(tester, '/people/planwho');
    await tap(tester, 'A child on this phone');
    await tap(tester, 'Save');
    expect(await db.select(db.profiles).get(), isEmpty);
    await tester.enterText(find.byType(TextField), 'Zayd');
    await tester.pumpAndSettle();
    await tap(tester, 'After school');
    await tap(tester, 'Bedtime');
    await tap(tester, 'Save');
    expect(find.text('Zayd'), findsWidgets);
    expect(find.text('Morning, After school'), findsOneWidget);
    expect(find.text('0 of 7'), findsOneWidget);
    final plan = await child();
    expect((plan.isChild, plan.isOnlyHere, plan.confirms), (true, true, true));
    // The child's steps are not the parent's day.
    await go(tester, '/today');
    expect(find.text('Morning'), findsNothing);
  });

  testWidgets('child mode shows one step at a time, and a grown-up leaves '
      '(S10, S13)', (tester) async {
    await open(tester);
    final id = await addSampleChild(db);
    await settle(tester);
    await go(tester, '/people/childhome?id=$id');
    expect(find.text('3 of 5'), findsOneWidget);
    await tap(tester, 'Start child mode');
    await tap(tester, 'Start');
    expect(find.text('Snack'), findsOneWidget);
    // Nothing else opens, not even from a reminder or with the back button.
    await go(tester, '/settings');
    expect(find.text('Snack'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Snack'), findsOneWidget);

    await tap(tester, 'Done');
    expect(find.text('Homework'), findsOneWidget);
    await tap(tester, 'Done');
    expect(find.text('Great job, Zayd!'), findsOneWidget);
    expect(find.text('Done'), findsNothing);

    await tap(tester, 'Hold for a grown-up');
    expect(find.text('Keep holding the button'), findsOneWidget);
    expect(lock.asked, 0);
    Future<void> hold() async {
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Hold for a grown-up')),
      );
      await tester.pump(const Duration(seconds: 2));
      await finger.up();
      await settle(tester);
    }

    lock.opens = false;
    await hold();
    expect(lock.asked, 1);
    expect(find.text('Great job, Zayd!'), findsOneWidget);
    lock.opens = true;
    await hold();
    expect(find.text('Start child mode'), findsOneWidget);
    expect(find.text('5 of 5'), findsOneWidget);
    expect(find.text('4 waiting'), findsOneWidget);

    await go(tester, '/today/inbox');
    await tap(tester, 'Zayd finished some steps');
    expect(find.textContaining('Marked by Zayd at 7:12'), findsOneWidget);
  });

  testWidgets('it is still child mode after the app was closed', (
    tester,
  ) async {
    await open(tester);
    final id = await addSampleChild(db);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
    await container.read(childModeProvider.notifier).change(id);
    expect(await ChildStore.inMode(db), id);
    await container.read(childStoreProvider).remove(id);
    // Nobody is locked in by a child who is gone.
    expect(await ChildStore.inMode(db), isNull);
  });

  testWidgets('a parent confirms, one by one or all (S13)', (tester) async {
    await open(tester);
    final id = await addSampleChild(db);
    await settle(tester);
    await go(tester, '/people/childhome?id=$id');
    // Only yesterday counts until the morning is confirmed.
    expect(find.text('2 waiting'), findsOneWidget);
    await tap(tester, 'Confirm steps');
    expect(find.text('Zayd, today'), findsOneWidget);
    await tap(tester, 'Brush teeth');
    Future<int> confirms() async => [
      for (final event in await db.select(db.events).get())
        if (event.action == 'confirm') event,
    ].length;
    expect(await confirms(), 1);
    // A second tap takes it back, with a new entry.
    await tap(tester, 'Brush teeth');
    expect((await db.select(db.events).get()).last.action, 'void');
    await tap(tester, 'Confirm all');
    expect(find.text('Confirmed'), findsOneWidget);
    expect(await confirms(), 3);
    expect(find.text('Nothing to confirm right now'), findsOneWidget);
  });

  testWidgets('the bell counts only what the page still lists', (tester) async {
    await open(tester);
    final id = await addSampleChild(db);
    await InboxStore(
      db,
      clock: SampleClock(),
    ).add('confirm/$id', InboxKind.confirm, spaceId: id, ref: '2027-01-26');
    await settle(tester);
    expect(find.bySemanticsLabel('Notifications, 1 new'), findsOneWidget);
    await go(tester, '/people/confirm?id=$id');
    await tap(tester, 'Confirm all');
    await go(tester, '/today');
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    await go(tester, '/today/inbox');
    expect(find.text('Nothing new'), findsOneWidget);
  });

  testWidgets('a parent changes the lists and takes the child away', (
    tester,
  ) async {
    await open(tester);
    final id = await addSampleChild(db);
    await settle(tester);
    await go(tester, '/people/childsteps?id=$id');
    await tap(tester, 'Bedtime');
    await tap(tester, 'Save');
    expect(find.text('Tidy up, Bath, Brush teeth, Story'), findsOneWidget);
    await tap(tester, 'Morning');
    await tester.enterText(find.byType(TextField).first, 'Mornings');
    await tester.pumpAndSettle();
    await tap(tester, 'Save');
    expect(find.text('Mornings'), findsOneWidget);
    // Nobody else changed it, so nobody is asked.
    expect(
      (await db.select(db.routines).get()).every((r) => r.changedBy == null),
      isTrue,
    );
    await tap(tester, 'I confirm finished steps');
    expect((await child()).confirms, isFalse);
    await tap(tester, 'Remove Zayd');
    await tap(tester, 'Remove Zayd');
    expect(await PeopleStore(db, clock: SampleClock()).read(), isEmpty);
    expect(await db.select(db.routines).get(), isEmpty);
    expect(await db.select(db.events).get(), isEmpty);
  });

  testWidgets('another parent is invited, and only then it goes online '
      '(S10)', (tester) async {
    await open(tester, signedIn: true);
    final id = await addSampleChild(db);
    await settle(tester);
    await go(tester, '/people/childhome?id=$id');
    expect((await child()).isOnlyHere, isTrue);
    await tap(tester, 'Add another parent');
    expect(find.textContaining('go online'), findsOneWidget);
    await tap(tester, 'Continue');
    expect(find.text('Send the link'), findsOneWidget);
    final plan = await child();
    expect((plan.isOnlyHere, plan.invite!.role), (false, PlanRole.parent));
  });
}
