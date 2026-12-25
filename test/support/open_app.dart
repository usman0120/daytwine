import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/backup.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/domain/city.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/platform/phone_zone.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_alarms.dart';
import 'fake_cloud.dart';
import 'fake_lock.dart';
import 'fake_phone.dart';
import 'fake_sign_in.dart';
import 'fake_widget.dart';
import 'sample_day.dart';

class Riyadh implements PhoneZone {
  @override
  Future<String> name() async => 'Asia/Riyadh';

  @override
  Duration offsetAt(DateTime utc) => const Duration(hours: 3);
}

const riyadhCity = City(
  name: 'Riyadh',
  urduName: 'ریاض',
  country: 'SA',
  latitude: 24.68773,
  longitude: 46.72185,
  zone: 'Asia/Riyadh',
);

/// The whole app at 4:20 PM on the sample day, with a database in memory.
Future<AppDatabase> openApp(
  WidgetTester tester, {
  bool empty = false,
  bool isNew = false,
  bool month = false,
  bool dark = false,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
  SampleClock? clock,
  FakeAlarms? alarms,
  FakePhone? phone,
  FakeLock? lock,
  FakeWidget? widget,
  FakeSignIn? signIn,
  FakeCloud? cloud,
  Account? account,
  AppFacts facts = const AppFacts(),
  // The prototype shows no Hijri date beside the day.
  PrayerSettings prayer = const PrayerSettings(showHijri: false),
}) async {
  // A file read in another test would never arrive in this one.
  rootBundle.clear();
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
  await SettingsStore(db).change(
    (s) => s.copyWith(
      started: !isNew,
      theme: dark ? ThemeChoice.dark : ThemeChoice.light,
      language: language,
    ),
  );
  await PrayerStore(db).change((_) => prayer);
  if (account != null) {
    await takeAccount(db, (
      uid: account.uid,
      email: account.email,
      name: account.name,
      way: account.way,
    ));
  }
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock ?? SampleClock()),
      phoneZoneProvider.overrideWithValue(Riyadh()),
      alarmsProvider.overrideWithValue(alarms ?? FakeAlarms()),
      phoneProvider.overrideWithValue(phone ?? FakePhone()),
      dayWidgetProvider.overrideWithValue(widget ?? FakeWidget()),
      phoneLockProvider.overrideWithValue(lock ?? FakeLock()),
      signInProvider.overrideWithValue(signIn ?? FakeSignIn()),
      cloudProvider.overrideWithValue(cloud ?? FakeCloud()),
      appFactsProvider.overrideWithValue(facts),
      // The real ones take a second on purpose.
      backupProvider.overrideWithValue(
        Backup(db, memory: 64, iterations: 1, inPlace: true),
      ),
    ],
  );
  addTearDown(container.dispose);
  await readStart(container);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DaytwineApp()),
  );
  await tester.pumpAndSettle();
  return db;
}
