import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_phone.dart';
import '../../support/open_app.dart';
import '../../support/sample_day.dart';

const _facts = AppFacts(
  supportEmail: 'help@example.com',
  website: 'https://example.com',
  store: 'https://play.example.com',
);

void main() {
  late AppDatabase db;
  late FakePhone phone;

  setUp(() => phone = FakePhone());

  Future<void> open(
    WidgetTester tester,
    String page, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
    bool isNew = false,
    bool empty = false,
    SampleClock? clock,
  }) async {
    db = await openApp(
      tester,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      phone: phone,
      facts: _facts,
      isNew: isNew,
      empty: empty,
      clock: clock,
    );
    tester.element(find.byType(Scaffold).first).go(page);
    await tester.pumpAndSettle();
  }

  Future<AppSettings> settings() => SettingsStore(db).read();

  Future<void> tap(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(words).last);
    await tester.pumpAndSettle();
  }

  group('images', () {
    for (final (name, page, dark, language, scale, height) in [
      ('settings_light', '', false, 'en', 1.0, 844.0),
      ('settings_dark', '', true, 'en', 1.0, 844.0),
      ('settings_urdu', '', false, 'ur', 1.0, 844.0),
      ('settings_urdu_200', '', false, 'ur', 2.0, 1900.0),
      ('looks_light', '/looks', false, 'en', 1.0, 844.0),
      ('looks_dark', '/looks', true, 'en', 1.0, 844.0),
      ('looks_urdu_200', '/looks', false, 'ur', 2.0, 1500.0),
      ('langs_light', '/langs', false, 'en', 1.0, 844.0),
      ('langs_200', '/langs', true, 'en', 2.0, 1700.0),
      ('langs_urdu', '/langs', false, 'ur', 1.0, 844.0),
      ('privs_light', '/privs', false, 'en', 1.0, 844.0),
      ('datas_light', '/datas', false, 'en', 1.0, 844.0),
      ('datas_urdu', '/datas', true, 'ur', 1.0, 844.0),
      ('helps_light', '/helps', false, 'en', 1.0, 844.0),
      ('report_light', '/report', false, 'en', 1.0, 844.0),
      ('about_light', '/about', false, 'en', 1.0, 844.0),
      ('legalp_urdu', '/legalp', false, 'ur', 1.0, 844.0),
      ('terms_dark', '/terms', true, 'en', 1.0, 844.0),
      ('health_light', '/health', false, 'en', 1.0, 844.0),
      ('newv_light', '/newv', false, 'en', 1.0, 844.0),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          '/settings$page',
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

    for (final (name, row, dark) in [
      ('sheet_backup', 'Save a backup file', false),
      ('sheet_clear', 'Clear this phone', false),
      ('sheet_clear_dark', 'Clear this phone', true),
    ]) {
      testWidgets(name, (tester) async {
        await open(tester, '/settings/datas', dark: dark);
        await tap(tester, row);
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }

    testWidgets('sheet_day_end', (tester) async {
      await open(tester, '/settings/langs');
      await tap(tester, 'My day ends at');
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/sheet_day_end.png'),
      );
    });

    testWidgets('restore_light', (tester) async {
      await open(tester, '/start/restore');
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/restore_light.png'),
      );
    });
  });

  testWidgets('every row that leads somewhere opens a page', (tester) async {
    await open(tester, '/settings', height: 1500);
    for (final row in [
      'Appearance',
      'Language and region',
      'Reminders',
      'Privacy and security',
      'Data and backup',
      'Help and support',
      'About Daytwine',
      'Privacy Policy',
      'Terms of Use',
    ]) {
      await tap(tester, row);
      expect(find.text('Sharing and privacy'), findsNothing, reason: row);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Sharing and privacy'), findsOneWidget, reason: row);
    }
  });

  group('appearance shows at once (X1)', () {
    BuildContext page(WidgetTester tester) =>
        tester.element(find.text('Preview'));

    testWidgets('theme and accent', (tester) async {
      await open(tester, '/settings/looks');
      expect(Theme.of(page(tester)).brightness, Brightness.light);
      await tap(tester, 'Dark');
      expect(Theme.of(page(tester)).brightness, Brightness.dark);
      final before = page(tester).palette.primary;
      await tap(tester, 'Rose');
      expect(page(tester).palette.primary, isNot(before));
      final kept = await settings();
      expect((kept.theme, kept.accent), (ThemeChoice.dark, 'rose'));
    });

    testWidgets('text size and motion', (tester) async {
      await open(tester, '/settings/looks');
      expect(MediaQuery.textScalerOf(page(tester)).scale(10), 10);
      await tap(tester, 'Large');
      expect(
        MediaQuery.textScalerOf(page(tester)).scale(10),
        moreOrLessEquals(11.4),
      );
      expect(MediaQuery.disableAnimationsOf(page(tester)), isFalse);
      await tap(tester, 'Less motion');
      expect(MediaQuery.disableAnimationsOf(page(tester)), isTrue);
    });

    testWidgets('large text stops at twice the usual size', (tester) async {
      await open(tester, '/settings/looks', textScale: 2, height: 1800);
      await tap(tester, 'Large');
      expect(MediaQuery.textScalerOf(page(tester)).scale(10), 20);
    });
  });

  group('language and region (X2)', () {
    testWidgets('the language changes at once', (tester) async {
      await open(tester, '/settings/langs');
      await tap(tester, 'اردو');
      expect(find.text('Language and region'), findsNothing);
      expect((await settings()).language, 'ur');
    });

    testWidgets('the week starts on the chosen day', (tester) async {
      await open(tester, '/settings/langs');
      await tap(tester, 'Week starts on');
      await tap(tester, 'Monday');
      expect((await settings()).firstWeekday, DateTime.sunday);
      await tap(tester, 'Save');
      expect((await settings()).firstWeekday, DateTime.monday);
      expect(find.text('Monday'), findsOneWidget);
    });

    testWidgets('24 hours are used on Today too', (tester) async {
      await open(tester, '/settings/langs');
      await tap(tester, 'Time format');
      expect(find.text('24-hour'), findsOneWidget);
      tester.element(find.text('24-hour')).go('/today');
      await tester.pumpAndSettle();
      expect(find.textContaining('05:21'), findsOneWidget);
    });

    testWidgets('after midnight it is still the day before', (tester) async {
      // Half past one at night on 27 January.
      final clock = SampleClock(DateTime.utc(2027, 1, 26, 22, 30));
      await open(tester, '/today', clock: clock);
      expect(find.text('Wednesday 27 January'), findsOneWidget);
      tester.element(find.text('Wednesday 27 January')).go('/settings/langs');
      await tester.pumpAndSettle();
      await tap(tester, 'My day ends at');
      await tap(tester, '3:00\u00a0AM');
      await tap(tester, 'Save');
      tester.element(find.text('Time format')).go('/today');
      await tester.pumpAndSettle();
      expect(find.text('Tuesday 26 January'), findsOneWidget);
    });
  });

  testWidgets('hidden words are kept', (tester) async {
    await open(tester, '/settings/privs');
    await tap(tester, 'Hide words in reminders');
    expect((await settings()).hideReminderText, isTrue);
  });

  group('data and backup (H6)', () {
    testWidgets('saves a table', (tester) async {
      await open(tester, '/settings/datas');
      await tap(tester, 'Export as a table');
      expect(phone.saved.keys, ['daytwine-2027-01-26.csv']);
      final text = utf8.decode(phone.saved.values.single);
      expect(text, contains('2027-01-26,Fajr,done,1,1,,05:21,'));
      expect(find.text('Export saved to your phone'), findsOneWidget);
    });

    testWidgets('says nothing when the person went back', (tester) async {
      phone.keeps = false;
      await open(tester, '/settings/datas');
      await tap(tester, 'Export as a table');
      expect(find.text('Export saved to your phone'), findsNothing);
    });

    testWidgets('a short password is not taken', (tester) async {
      await open(tester, '/settings/datas');
      await tap(tester, 'Save a backup file');
      await tester.enterText(find.byType(TextField), '123456789');
      await tester.pumpAndSettle();
      await tap(tester, 'Save the file');
      expect(phone.saved, isEmpty);
    });

    testWidgets('a backup comes back after the phone was cleared', (
      tester,
    ) async {
      await open(tester, '/settings/datas');
      await tap(tester, 'Save a backup file');
      await tester.enterText(find.byType(TextField), 'a long password');
      await tester.pumpAndSettle();
      await tap(tester, 'Save the file');
      expect(phone.saved.keys, ['daytwine-2027-01-26.backup']);
      expect(find.text('Backup saved to your phone'), findsOneWidget);

      await tap(tester, 'Clear this phone');
      expect(await db.select(db.routines).get(), isNotEmpty);
      await tap(tester, 'Clear this phone');
      expect(await db.select(db.routines).get(), isEmpty);
      expect(find.text('Start'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      phone.chosen = phone.saved.values.single;
      await tap(tester, 'Restore a backup');
      await tap(tester, 'Open a backup file');
      await tester.enterText(find.byType(TextField), 'not the password');
      await tester.pumpAndSettle();
      await tap(tester, 'Restore');
      expect(find.textContaining('does not open this file'), findsOneWidget);
      expect(await db.select(db.routines).get(), isEmpty);
      await tester.enterText(find.byType(TextField), 'a long password');
      await tester.pumpAndSettle();
      await tap(tester, 'Restore');
      expect(find.text('3 of 8 done'), findsOneWidget);
      expect(find.text('Your backup is back'), findsOneWidget);
    });

    testWidgets('warns before a backup replaces something', (tester) async {
      phone.chosen = Uint8List(4);
      await open(tester, '/start/restore');
      await tap(tester, 'Open a backup file');
      expect(find.textContaining('takes the place of'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'anything');
      await tester.pumpAndSettle();
      await tap(tester, 'Restore');
      expect(find.textContaining('not a Daytwine backup'), findsOneWidget);
      expect(await db.select(db.routines).get(), isNotEmpty);
    });
  });

  group('help and about', () {
    testWidgets('an answer opens and closes', (tester) async {
      await open(tester, '/settings/helps');
      const answer = 'Open Calendar, choose Week, and tap the square.';
      expect(find.text(answer), findsNothing);
      await tap(tester, 'How do I fix a past day?');
      expect(find.text(answer), findsOneWidget);
      await tap(tester, 'How do I fix a past day?');
      expect(find.text(answer), findsNothing);
    });

    testWidgets('writes the first words of an email', (tester) async {
      await open(tester, '/settings/helps');
      await tap(tester, 'Write to us');
      await tap(tester, 'Send');
      expect(phone.links, isEmpty, reason: 'nothing is written yet');
      await tap(tester, 'Idea');
      await tester.enterText(find.byType(TextField), 'More colours & sizes');
      await tester.pumpAndSettle();
      await tap(tester, 'Send');
      final link = phone.links.single;
      expect(link.scheme, 'mailto');
      expect(link.path, 'help@example.com');
      expect(Uri.decodeComponent(link.query), contains('Daytwine: Idea'));
      expect('$link', contains('More%20colours%20%26%20sizes'));
      expect('$link', contains('Test%20phone'));
    });

    testWidgets('phone details are left out when asked', (tester) async {
      await open(tester, '/settings/report');
      await tap(tester, 'Add phone details');
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pumpAndSettle();
      await tap(tester, 'Send');
      expect('${phone.links.single}', isNot(contains('Test')));
    });

    testWidgets('the website opens in the browser', (tester) async {
      await open(tester, '/settings/about');
      await tap(tester, 'Website');
      expect(phone.links, [Uri.parse('https://example.com')]);
      expect(find.text(appVersion), findsOneWidget);
    });

    testWidgets('licences open offline', (tester) async {
      await open(tester, '/settings/lic', height: 1200);
      await tap(tester, 'Readex Pro');
      expect(find.textContaining('SIL OPEN FONT LICENSE'), findsWidgets);
    });

    test('the version is the one in pubspec.yaml', () {
      final version = RegExp(
        r'^version: ([\d.]+)',
        multiLine: true,
      ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
      expect(appVersion, version);
    });
  });

  test('settings from a file keep only sensible values', () {
    final read = AppSettings.fromJson(const {
      'dayEndsAt': 900,
      'use24Hours': 'yes',
      'firstWeekday': 3,
    });
    expect(
      (read.dayEndsAt, read.use24Hours, read.firstWeekday),
      (0, null, DateTime.sunday),
    );
    const all = AppSettings(dayEndsAt: 180, use24Hours: true);
    expect(AppSettings.fromJson(all.toJson()), all);
  });
}
