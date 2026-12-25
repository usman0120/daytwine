import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_lock.dart';
import '../support/open_app.dart';
import '../support/sample_child.dart';
import '../support/sample_day.dart';

/// The app lock.
void main() {
  late FakeLock lock;
  late SampleClock clock;
  setUp(() {
    lock = FakeLock();
    clock = SampleClock(DateTime.utc(2027, 1, 26, 13, 20));
  });

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(Scaffold, skipOffstage: false).last),
  );

  Future<void> leaveFor(WidgetTester tester, Duration time) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    clock.now = clock.now!.add(time);
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  }

  Future<void> turnOn(WidgetTester tester) async {
    await openApp(tester, lock: lock, clock: clock);
    GoRouter.of(tester.element(find.byType(Scaffold).last))
        .go('/settings/privs');
    await tester.pumpAndSettle();
    await tester.tap(find.text('App lock'));
    await tester.pumpAndSettle();
  }

  testWidgets('it needs a lock on the phone', (tester) async {
    lock.has = false;
    await turnOn(tester);
    expect(find.text('Set a screen lock on this phone first'), findsOneWidget);
    expect(container(tester).read(appLockProvider).isOn, isFalse);
  });

  testWidgets('it stays off when the lock was not opened', (tester) async {
    lock.opens = false;
    await turnOn(tester);
    expect(container(tester).read(appLockProvider).isOn, isFalse);
    expect(lock.hides, isFalse);
  });

  testWidgets('it covers the app after a minute away', (tester) async {
    await turnOn(tester);
    expect(lock.hides, isTrue);
    await leaveFor(tester, const Duration(seconds: 30));
    expect(find.text('Daytwine is locked'), findsNothing);

    lock.opens = false;
    await leaveFor(tester, const Duration(minutes: 2));
    expect(find.text('Daytwine is locked'), findsOneWidget);
    expect(find.text('App lock').hitTestable(), findsNothing);
    // A screen reader reads nothing of what is below either.
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(find.semantics.byLabel(RegExp('App lock')), findsNothing);
    handle.dispose();

    lock.opens = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('App lock').hitTestable(), findsOneWidget);
    // The next start asks again.
    await container(tester).read(appLockProvider.notifier).read();
    expect(container(tester).read(appLockProvider).isLocked, isTrue);
  });

  testWidgets('nobody is shut out when the phone lost its lock', (
    tester,
  ) async {
    await turnOn(tester);
    lock
      ..has = false
      ..opens = false;
    await leaveFor(tester, const Duration(minutes: 2));
    expect(find.text('Daytwine is locked'), findsNothing);
  });

  testWidgets('a child goes on where they were', (tester) async {
    final db = await openApp(tester, lock: lock, clock: clock);
    final id = await addSampleChild(db);
    await writeKey(db, 'app_lock', '1');
    await container(tester).read(childModeProvider.notifier).change(id);
    await container(tester).read(appLockProvider.notifier).read();
    await tester.pumpAndSettle();
    expect(find.text('Daytwine is locked'), findsNothing);
    expect(find.text('Hold for a grown-up'), findsOneWidget);
  });

  for (final (name, dark, language, scale) in [
    ('light', false, 'en', 1.0),
    ('dark', true, 'en', 1.0),
    ('urdu', false, 'ur', 1.0),
    ('text_200', false, 'en', 2.0),
  ]) {
    testWidgets('image $name', (tester) async {
      lock.opens = false;
      final db = await openApp(
        tester,
        lock: lock,
        dark: dark,
        language: language,
        textScale: scale,
      );
      await writeKey(db, 'app_lock', '1');
      await container(tester).read(appLockProvider.notifier).read();
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/lock_$name.png'),
      );
    });
  }
}
