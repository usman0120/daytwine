import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_alarms.dart';
import '../../support/open_app.dart';

void main() {
  late AppDatabase db;
  late FakeAlarms alarms;

  setUp(() => alarms = FakeAlarms());

  Future<void> open(
    WidgetTester tester,
    String page, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
  }) async {
    db = await openApp(
      tester,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      alarms: alarms,
    );
    tester.element(find.text(language == 'ur' ? 'آج' : 'Today').last).go(page);
    await tester.pumpAndSettle();
  }

  /// The alarms are planned a moment after a change.
  Future<void> planned(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  group('images', () {
    for (final (name, page, dark, language, scale, height) in [
      ('rems_light', 'rems', false, 'en', 1.0, 844.0),
      ('rems_dark', 'rems', true, 'en', 1.0, 844.0),
      ('rems_urdu', 'rems', false, 'ur', 1.0, 844.0),
      ('rems_urdu_200', 'rems', false, 'ur', 2.0, 1700.0),
      ('remcheck_light', 'remcheck', false, 'en', 1.0, 844.0),
      ('remcheck_dark', 'remcheck', true, 'en', 1.0, 844.0),
      ('remcheck_200', 'remcheck', false, 'en', 2.0, 1200.0),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          '/settings/$page',
          dark: dark,
          language: language,
          textScale: scale,
          height: height,
        );
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }

    testWidgets('remcheck_problems', (tester) async {
      alarms = FakeAlarms(allowed: false, exact: false, battery: true);
      await open(tester, '/settings/remcheck');
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/remcheck_problems.png'),
      );
    });
  });

  testWidgets('switches are kept', (tester) async {
    await open(tester, '/settings/rems');
    await tester.tap(find.text('Vibration'));
    await tester.tap(find.text('Quiet at night'));
    await tester.pumpAndSettle();
    final settings = await SettingsStore(db).read();
    expect(settings.vibration, isFalse);
    expect(settings.quietAtNight, isFalse);
    expect(settings.sound, isTrue);
  });

  testWidgets('the evening reminder is off until chosen', (tester) async {
    alarms.allowed = false;
    await open(tester, '/settings/rems');
    expect(alarms.waiting, isEmpty);
    await tester.ensureVisible(find.text('Finish my day'));
    await tester.tap(find.text('Finish my day'));
    await planned(tester);
    expect(alarms.asked, contains('allow'));
    expect(alarms.titles.toSet(), {'Finish your day'});
    expect(alarms.waiting, hasLength(7));
  });

  testWidgets('a problem can be fixed from its row', (tester) async {
    alarms = FakeAlarms(allowed: false, exact: false, battery: true);
    await open(tester, '/settings/remcheck');
    await tester.tap(find.text('Exact time allowed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Battery limits'));
    await tester.pumpAndSettle();
    alarms.answer = false;
    await tester.tap(find.text('Notifications allowed'));
    await tester.pumpAndSettle();
    expect(alarms.asked, ['daily', 'exact', 'battery', 'allow', 'settings']);
    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets('a test reminder comes in ten seconds', (tester) async {
    await open(tester, '/settings/remcheck');
    await tester.tap(find.text('Send a test reminder'));
    await tester.pumpAndSettle();
    expect(alarms.times, [DateTime.utc(2027, 1, 26, 13, 20, 10)]);
    expect(
      find.text('A test reminder will arrive in 10 seconds'),
      findsOneWidget,
    );
  });

  testWidgets('a reminder is chosen while editing', (tester) async {
    alarms = FakeAlarms(allowed: false, exact: false);
    await open(tester, '/today/edit?id=study', height: 1300);
    expect(find.text('no reminder'), findsOneWidget);
    await tester.tap(find.text('Reminder'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DaytwineApp),
      matchesGoldenFile('goldens/reminder_sheet.png'),
    );
    await tester.tap(find.textContaining('At ').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('a reminder at'), findsOneWidget);
    expect(alarms.asked, ['daily']);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    // Android is asked only now, and the exact time with its reason.
    expect(alarms.asked, ['daily', 'allow']);
    await tester.tap(find.text('Allow exact time'));
    await planned(tester);
    expect(alarms.asked, ['daily', 'allow', 'exact']);
    expect(alarms.titles.toSet(), {'Study'});
  });

  testWidgets('Today tells when the phone holds reminders back', (
    tester,
  ) async {
    alarms = FakeAlarms(allowed: false)..answer = false;
    await open(tester, '/today');
    const words = 'Reminders are off in your phone. Tap to allow them.';
    expect(find.text(words), findsNothing);
    await db
        .into(db.reminders)
        .insert(RemindersCompanion.insert(routineId: 'study', slot: 0));
    await tester.pumpAndSettle();
    expect(find.text(words), findsOneWidget);
    await expectLater(
      find.byType(DaytwineApp),
      matchesGoldenFile('goldens/today_reminders_off.png'),
    );
    await tester.tap(find.text(words));
    await tester.pumpAndSettle();
    expect(find.text('Reminder check'), findsOneWidget);
  });

  testWidgets('a tap on a reminder opens its page', (tester) async {
    await open(tester, '/calendar');
    alarms.tap((
      button: AlarmButton.start,
      payload: '{"owner":"study","day":"2027-01-26","slot":0}',
    ));
    await tester.pumpAndSettle();
    expect(find.text('Study'), findsOneWidget);
    expect(
      GoRouter.of(tester.element(find.text('Study'))).state.uri.path,
      '/today/timer',
    );
  });
}
