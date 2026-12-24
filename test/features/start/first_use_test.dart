import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_alarms.dart';
import '../../support/open_app.dart';

void main() {
  late AppDatabase db;
  late FakeAlarms alarms;

  setUp(() => alarms = FakeAlarms(allowed: false));

  Future<void> open(
    WidgetTester tester, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
    String? page,
  }) async {
    db = await openApp(
      tester,
      empty: true,
      isNew: true,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      alarms: alarms,
    );
    if (page != null) {
      tester.element(find.byType(Scaffold).last).go(page);
      await tester.pumpAndSettle();
    }
  }

  Future<void> planned(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  group('images', () {
    for (final (name, page, dark, language, scale, height) in [
      ('welcome_light', null, false, 'en', 1.0, 844.0),
      ('welcome_dark', null, true, 'en', 1.0, 844.0),
      ('welcome_urdu', null, false, 'ur', 1.0, 844.0),
      ('welcome_200', null, false, 'en', 2.0, 844.0),
      ('packs_light', '/start/packs', false, 'en', 1.0, 844.0),
      ('packs_urdu', '/start/packs', false, 'ur', 1.0, 844.0),
      ('remask_light', '/start/remask', false, 'en', 1.0, 844.0),
      ('remask_dark', '/start/remask', true, 'en', 1.0, 844.0),
      ('remask_urdu_200', '/start/remask', false, 'ur', 2.0, 1500.0),
      ('templates_light', '/today/templates', false, 'en', 1.0, 844.0),
      ('templates_urdu', '/today/templates', false, 'ur', 1.0, 900.0),
      ('pack_light', '/today/pack?id=care', false, 'en', 1.0, 844.0),
      ('pack_dark', '/today/pack?id=parent', true, 'en', 1.0, 844.0),
      ('pack_urdu_200', '/today/pack?id=child', false, 'ur', 2.0, 1100.0),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          height: height,
        );
        if (page != null) {
          tester.element(find.byType(Scaffold).last).go(page);
          await tester.pumpAndSettle();
        }
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }
  });

  testWidgets('a new person ends on a filled day, with no reminder', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await planned(tester);

    expect(find.text('0 of 9 done'), findsOneWidget);
    expect(await db.select(db.routines).get(), hasLength(8));
    expect(await db.select(db.reminders).get(), isEmpty);
    expect(alarms.asked, isNot(contains('allow')));
    expect(alarms.waiting, isEmpty);
    expect((await SettingsStore(db).read()).started, isTrue);
  });

  testWidgets('chosen reminders are set after Android was asked', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For a parent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water, every 2 hours'));
    await tester.tap(find.text('Evening: finish your day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow reminders'));
    await planned(tester);

    expect(alarms.asked, contains('allow'));
    // Water and meals are in both packs, and come once.
    final names = [for (final r in await db.select(db.routines).get()) r.title];
    expect(names.where((n) => n == 'Drink water'), hasLength(1));
    expect(names.where((n) => n == 'Meals'), hasLength(1));
    expect(alarms.titles.toSet(), {'Drink water', 'Finish your day'});
    // Today at 5, 7 and 9 PM, then 9 AM to 9 PM on the other six days.
    expect(alarms.titles.where((t) => t == 'Drink water'), hasLength(45));
  });

  testWidgets('nothing has to be picked', (tester) async {
    await open(tester, page: '/start/packs');
    await tester.tap(find.text('Everyday care'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Water, every 2 hours'), findsNothing);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('A fresh start'), findsOneWidget);
  });

  testWidgets('the language changes at once and stays (X2)', (tester) async {
    await open(tester);
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(find.text('شروع'), findsOneWidget);
    expect((await SettingsStore(db).read()).language, 'ur');
  });

  testWidgets('a pack is added in 3 taps, without what is there (R1)', (
    tester,
  ) async {
    db = await openApp(tester, empty: true, alarms: alarms);
    await tester.tap(find.text('Browse ready routines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Everyday care'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my day'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 done'), findsOneWidget);

    tester.element(find.text('0 of 6 done')).go('/today/pack?id=care');
    await tester.pumpAndSettle();
    expect(find.text('What you already have is not ticked.'), findsOneWidget);
    await tester.tap(find.text('Bath'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my day'));
    await tester.pumpAndSettle();
    expect(await db.select(db.routines).get(), hasLength(6));
  });

  testWidgets('someone who has routines never sees the welcome', (
    tester,
  ) async {
    await openApp(tester, isNew: true, alarms: alarms);
    expect(find.text('3 of 8 done'), findsOneWidget);
  });
}
