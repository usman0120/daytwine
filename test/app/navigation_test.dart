import 'package:daytwine/app/widgets/app_tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/open_app.dart';

/// Opening pages and Android's Back.
void main() {
  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).last));

  AppTab tab(WidgetTester tester) =>
      tester.widget<AppTabs>(find.byType(AppTabs)).current;

  Future<bool> back(WidgetTester tester) async {
    final stayed = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    return stayed;
  }

  testWidgets('two quick taps open a page once', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    // Both arrive before the page is drawn.
    await tester.tap(find.text('Appearance'));
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);
    expect(await back(tester), isTrue);
    expect(find.text('Theme'), findsNothing);
    // It opens again, and other pages open on top of it.
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);
  });

  testWidgets('Back returns to the page it was opened from', (tester) async {
    await openApp(tester);
    router(tester).go('/calendar');
    await tester.pumpAndSettle();
    for (final page in ['/calendar/insights', '/calendar/goals']) {
      router(tester).push(page).ignore();
      await tester.pumpAndSettle();
    }
    expect(find.text('Goals'), findsWidgets);
    await back(tester);
    expect(find.text('Insights'), findsWidgets);
    await back(tester);
    expect(tab(tester), AppTab.calendar);
  });

  testWidgets('Back on another tab goes to Today, and then leaves', (
    tester,
  ) async {
    await openApp(tester);
    for (final name in ['Calendar', 'People', 'Settings']) {
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      expect(tab(tester).name, name.toLowerCase());
      expect(await back(tester), isTrue);
      expect(tab(tester), AppTab.today);
    }
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    await back(tester);
    expect(calls, contains('SystemNavigator.pop'));
  });
}
