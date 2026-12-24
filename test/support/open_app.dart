import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/appearance.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/platform/phone_zone.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_alarms.dart';
import 'sample_day.dart';

class Riyadh implements PhoneZone {
  @override
  Future<String> name() async => 'Asia/Riyadh';

  @override
  Duration offsetAt(DateTime utc) => const Duration(hours: 3);
}

class _Look extends AppearanceNotifier {
  _Look(this.look);
  final Appearance look;

  @override
  Appearance build() => look;
}

/// The whole app at 4:20 PM on the sample day, with a database in memory.
Future<AppDatabase> openApp(
  WidgetTester tester, {
  bool empty = false,
  bool month = false,
  bool dark = false,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
  SampleClock? clock,
  FakeAlarms? alarms,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  if (!empty) await addSampleDay(db, urdu: language == 'ur', month: month);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock ?? SampleClock()),
        phoneZoneProvider.overrideWithValue(Riyadh()),
        alarmsProvider.overrideWithValue(alarms ?? FakeAlarms()),
        appearanceProvider.overrideWith(
          () => _Look(
            Appearance(
              mode: dark ? ThemeMode.dark : ThemeMode.light,
              locale: Locale(language),
            ),
          ),
        ),
      ],
      child: const DaytwineApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}
