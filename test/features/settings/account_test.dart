import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_alarms.dart';
import '../../support/fake_cloud.dart';
import '../../support/fake_sign_in.dart';
import '../../support/open_app.dart';
import '../../support/sample_day.dart';

const _sara = Account(
  uid: 'sara',
  way: SignInWay.email,
  email: 'sara@example.com',
  name: 'Sara',
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String page) async {
  tester.element(find.byType(Scaffold).last).go(page);
  await _settle(tester);
}

ProviderContainer _app(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).last));

void main() {
  Future<void> fill(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextField).first, email);
    await tester.enterText(find.byType(TextField).last, password);
    await tester.pumpAndSettle();
  }

  testWidgets('a guest makes an account, and everything goes up', (
    tester,
  ) async {
    final cloud = FakeCloud();
    final alarms = FakeAlarms();
    await openApp(tester, cloud: cloud, alarms: alarms);
    await _open(tester, '/settings');
    await tester.tap(find.text('You use Daytwine without an account'));
    await _settle(tester);
    expect(find.text('Continue with Google'), findsNothing);
    await fill(tester, 'sara@example.com', 'a long password');
    // Not without the age.
    await tester.tap(find.text('Create account'));
    await _settle(tester);
    expect(cloud.docs, isEmpty);
    await tester.tap(find.text('I am 16 or older'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await _settle(tester);
    expect(find.text('Profile'), findsOneWidget);
    expect(cloud.docs, contains('spaces/p_sara'));
    expect(cloud.docs.keys.where((k) => k.contains('/routines/')), isNotEmpty);
    expect(alarms.asked, contains('sync'));

    await tester.enterText(find.byType(TextField), 'Sara Khan');
    await _settle(tester);
    await _app(tester).read(syncProvider).run(force: true);
    expect(cloud.docs['users/sara']!.data['name'], 'Sara Khan');
    await _open(tester, '/settings');
    expect(find.text('Sara Khan'), findsOneWidget);
    expect(find.textContaining('Signed in. Backed up'), findsOneWidget);
  });

  testWidgets('what went wrong is told, and nothing changes', (tester) async {
    final signIn = FakeSignIn()..passwords['sara@example.com'] = 'other one!';
    await openApp(tester, signIn: signIn);
    await _open(tester, '/start/signin');
    await tester.tap(find.text('I am 16 or older'));
    await fill(tester, 'sara@example.com', 'a long password');
    await tester.tap(find.text('Create account'));
    await _settle(tester);
    expect(find.textContaining('do not match'), findsOneWidget);
    signIn.problem = SignInProblem.offline;
    await tester.tap(find.text('Create account'));
    await _settle(tester);
    expect(find.textContaining('There is no connection'), findsOneWidget);
    signIn.problem = null;
    await tester.tap(find.text('I forgot my password'));
    await _settle(tester);
    expect(signIn.mails, ['sara@example.com']);
    expect(_app(tester).read(accountProvider).value, isNull);
  });

  testWidgets('a new phone gets the routines back', (tester) async {
    final cloud = FakeCloud();
    final signIn = FakeSignIn()
      ..passwords['sara@example.com'] = 'a long password';
    // The first phone.
    await openApp(tester, cloud: cloud, signIn: signIn, account: _sara);
    await _settle(tester);
    expect(cloud.docs, isNotEmpty);
    await tester.pumpWidget(const SizedBox());
    await openApp(
      tester,
      empty: true,
      isNew: true,
      cloud: cloud,
      signIn: signIn,
    );
    await tester.tap(find.text('Restore a backup'));
    await _settle(tester);
    await tester.tap(find.text('Sign in and restore'));
    await _settle(tester);
    await fill(tester, 'sara@example.com', 'a long password');
    await tester.tap(find.widgetWithText(InkWell, 'Sign in'));
    await _settle(tester);
    expect(find.text('Your routines are back'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
  });

  testWidgets('changes go out by themselves after a while', (tester) async {
    final cloud = FakeCloud();
    await openApp(tester, cloud: cloud, account: _sara);
    await _settle(tester);
    await tester.pump(const Duration(seconds: 25));
    await _settle(tester);
    cloud.writes = 0;
    await tester.tap(find.text('+1').first);
    await _settle(tester);
    expect(cloud.writes, 0);
    await tester.pump(const Duration(seconds: 25));
    await _settle(tester);
    expect(cloud.writes, 1);
  });

  testWidgets('sync can be switched off, and says when it cannot go on', (
    tester,
  ) async {
    final cloud = FakeCloud();
    final alarms = FakeAlarms();
    await openApp(tester, cloud: cloud, alarms: alarms, account: _sara);
    await _settle(tester);
    await _open(tester, '/settings/datas');
    expect(find.textContaining('Last synced'), findsOneWidget);
    cloud.problem = CloudProblem.offline;
    await tester.tap(find.text('Sync now'));
    await _settle(tester);
    expect(find.textContaining('No connection now'), findsOneWidget);
    cloud.problem = CloudProblem.signedOut;
    await tester.tap(find.text('Sync now'));
    await _settle(tester);
    expect(find.text('Sign in again to go on syncing'), findsWidgets);
    await tester.tap(find.text('Sync and backup'));
    await _settle(tester);
    expect(find.text('Sync now'), findsNothing);
    expect(alarms.asked.last, 'no sync');
  });

  testWidgets('deleting asks who it is, then leaves nothing', (tester) async {
    final cloud = FakeCloud();
    final signIn = FakeSignIn();
    await signIn.withEmail('sara@example.com', 'a long password');
    final db = await openApp(
      tester,
      cloud: cloud,
      signIn: signIn,
      account: _sara,
    );
    await _settle(tester);
    // A plan one only helps with stays, and this cloud does not know it.
    await db.customStatement("DELETE FROM spaces WHERE id = 'someone'");
    cloud.docs.remove('spaces/someone');
    await _open(tester, '/settings/del1');
    await tester.tap(find.text('Continue'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'delete');
    await tester.enterText(find.byType(TextField).last, 'wrong');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete my account'));
    await _settle(tester);
    expect(find.textContaining('do not match'), findsOneWidget);
    expect(cloud.docs, contains('users/sara'));

    await tester.enterText(find.byType(TextField).last, 'a long password');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete my account'));
    await _settle(tester);
    expect(find.text('Your account is deleted'), findsOneWidget);
    expect(cloud.docs, isEmpty);
    expect(signIn.passwords, isEmpty);
    expect(await db.select(db.events).get(), isEmpty);
    await tester.tap(find.text('Start again'));
    await _settle(tester);
    expect(find.text('Restore a backup'), findsOneWidget);
  });

  testWidgets('signing out keeps the day on the phone', (tester) async {
    await openApp(tester, account: _sara);
    await _settle(tester);
    await _open(tester, '/settings/profile');
    await tester.tap(find.text('Sign out'));
    await _settle(tester);
    expect(find.text('You use Daytwine without an account'), findsOneWidget);
    await _open(tester, '/today');
    expect(find.text('Water'), findsOneWidget);
  });

  for (final (name, dark, language, scale) in const [
    ('light', false, 'en', 1.0),
    ('dark', true, 'en', 1.0),
    ('urdu', false, 'ur', 1.0),
    ('large', false, 'en', 2.0),
  ]) {
    for (final page in const [
      ('signin', '/start/signin'),
      ('profile', '/settings/profile'),
      ('del1', '/settings/del1'),
      ('del2', '/settings/del2'),
      ('deleted', '/start/deleted'),
      ('datas', '/settings/datas'),
    ]) {
      testWidgets('${page.$1} looks right, $name', (tester) async {
        await openApp(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          signIn: FakeSignIn()..google = true,
          account: _sara,
          clock: SampleClock(),
        );
        await _settle(tester);
        await _open(tester, page.$2);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/account_${page.$1}_$name.png'),
        );
      });
    }
  }
}
