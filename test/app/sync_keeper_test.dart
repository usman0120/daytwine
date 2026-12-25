import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_cloud.dart';
import '../support/open_app.dart';
import '../support/sample_day.dart';
import '../support/sample_people.dart';

/// When the app looks for news from other people.
void main() {
  final start = DateTime.utc(2027, 1, 26, 13, 20);
  late FakeCloud cloud;
  late SampleClock clock;
  late AppDatabase db;

  Future<void> open(WidgetTester tester, {Account? account = me}) async {
    cloud = FakeCloud();
    clock = SampleClock(start);
    db = await openApp(tester, account: account, cloud: cloud, clock: clock);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Future<DateTime?> last() async =>
      (await AccountStore(db).watchState().first).at;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('People looks for news, at most every 5 minutes', (tester) async {
    await open(tester);
    expect(await last(), start);

    clock.now = start.add(const Duration(minutes: 4));
    await tap(tester, 'People');
    expect(await last(), start);

    clock.now = start.add(const Duration(minutes: 6));
    await tap(tester, 'Today');
    await tap(tester, 'Calendar');
    expect(await last(), start);
    await tap(tester, 'People');
    expect(await last(), clock.now);
  });

  testWidgets('Daily updates looks too, also from another tab', (tester) async {
    await open(tester);
    clock.now = start.add(const Duration(minutes: 6));
    GoRouter.of(tester.element(find.byType(Scaffold).last))
        .push('/updates/cards')
        .ignore();
    await tester.pumpAndSettle();
    expect(await last(), clock.now);
  });

  testWidgets('coming back to an open People page looks', (tester) async {
    await open(tester);
    await tap(tester, 'People');
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    clock.now = start.add(const Duration(minutes: 6));
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(await last(), clock.now);
  });

  testWidgets('without an account nothing is asked', (tester) async {
    await open(tester, account: null);
    await tap(tester, 'People');
    expect(await last(), isNull);
    expect(cloud.reads, 0);
  });
}
