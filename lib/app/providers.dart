import 'dart:async';

import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/reminders/reminder_sync.dart';
import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/backup.dart';
import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/makeup_store.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/ramadan_store.dart';
import 'package:daytwine/data/reminder_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/account_work.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/firebase_sign_in.dart';
import 'package:daytwine/data/remote/firestore_cloud.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/data/remote/usage.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:daytwine/platform/day_widget.dart';
import 'package:daytwine/platform/phone.dart';
import 'package:daytwine/platform/phone_alarms.dart';
import 'package:daytwine/platform/phone_lock.dart';
import 'package:daytwine/platform/phone_zone.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final phoneZoneProvider = Provider<PhoneZone>((ref) => const PhoneZone());

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onPhone();
  ref.onDispose(db.close);
  return db;
});

/// Where logs come from: the app, a reminder or the widget.
final logSourceProvider = Provider<String>((ref) => 'app');

final dayWidgetProvider = Provider<DayWidget>(
  (ref) => const AndroidDayWidget(),
);

final dayLogProvider = Provider<DayLog>(
  (ref) => DayLog(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    zoneName: ref.watch(phoneZoneProvider).name,
    source: ref.watch(logSourceProvider),
  ),
);

final timerStoreProvider = Provider<TimerStore>(
  (ref) => TimerStore(
    ref.watch(databaseProvider),
    ref.watch(dayLogProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Every timer that was started and not finished.
final timersProvider = StreamProvider<Map<TimerKey, FocusTimer>>(
  (ref) => ref.watch(timerStoreProvider).watch(),
);

final pauseStoreProvider = Provider<PauseStore>(
  (ref) => PauseStore(ref.watch(databaseProvider)),
);

final goalStoreProvider = Provider<GoalStore>(
  (ref) => GoalStore(ref.watch(databaseProvider)),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(databaseProvider)),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsStoreProvider).watch(),
);

/// What was read before the first picture: the settings, and whether the
/// person is new here.
class StartNotifier extends Notifier<({AppSettings settings, bool isNew})> {
  @override
  ({AppSettings settings, bool isNew}) build() =>
      (settings: const AppSettings(started: true), isNew: false);

  Future<void> read() async {
    final settings = await ref.read(settingsStoreProvider).read();
    state = (
      settings: settings,
      // Someone who has routines was here before these screens were.
      isNew:
          !settings.started && !await ref.read(routineStoreProvider).hasAny(),
    );
  }
}

final startProvider =
    NotifierProvider<StartNotifier, ({AppSettings settings, bool isNew})>(
      StartNotifier.new,
    );

Future<void> readStart(ProviderContainer container) async {
  await container.read(startProvider.notifier).read();
  await container.read(childModeProvider.notifier).read();
  await container.read(appLockProvider.notifier).read();
}

/// The settings now. It is never empty, not even in the first picture.
final currentSettingsProvider = Provider<AppSettings>(
  (ref) =>
      ref.watch(settingsProvider).value ?? ref.watch(startProvider).settings,
);

final phoneProvider = Provider<Phone>((ref) => const AndroidPhone());

final phoneLockProvider = Provider<PhoneLock>(
  (ref) => const AndroidPhoneLock(),
);

final childStoreProvider = Provider<ChildStore>(
  (ref) => ChildStore(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    zoneName: ref.watch(phoneZoneProvider).name,
  ),
);

/// The app lock: chosen by the person, and opened by the phone itself.
typedef AppLock = ({bool isOn, bool isLocked});

class AppLockNotifier extends Notifier<AppLock> {
  /// Holds something while the lock is on.
  static const key = 'app_lock';

  /// Android's own question also sends the app to the back for a moment.
  bool _isAsking = false;

  AppDatabase get _db => ref.read(databaseProvider);
  PhoneLock get _phone => ref.read(phoneLockProvider);

  @override
  AppLock build() => (isOn: false, isLocked: false);

  Future<void> read() async {
    final isOn = await readKey(_db, key) != null;
    state = (isOn: isOn, isLocked: isOn);
  }

  Future<bool> hasPhoneLock() => _phone.isSet();

  /// Both ways need the lock, so nobody else switches it off. False when it
  /// was not opened.
  Future<bool> change({required String title, required bool isOn}) async {
    if (!await _ask(title)) return false;
    await writeKey(_db, key, isOn ? '1' : null);
    state = (isOn: isOn, isLocked: false);
    await _phone.hideContent(isOn: isOn);
    return true;
  }

  Future<void> unlock(String title) async {
    if (!state.isLocked || _isAsking) return;
    // Without a phone lock there is nothing to ask, and nobody is shut out.
    if (await _ask(title)) state = (isOn: state.isOn, isLocked: false);
  }

  /// The app was away for some time.
  void lock() {
    // A child has the phone. Leaving child mode asks for the lock anyway.
    if (!state.isOn || _isAsking || ref.read(childModeProvider) != null) return;
    state = (isOn: true, isLocked: true);
  }

  Future<bool> _ask(String title) async {
    _isAsking = true;
    try {
      return !await _phone.isSet() || await _phone.ask(title);
    } finally {
      _isAsking = false;
    }
  }
}

final appLockProvider = NotifierProvider<AppLockNotifier, AppLock>(
  AppLockNotifier.new,
);

/// The child who has the phone now, or null. Nothing else opens meanwhile.
class ChildModeNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  Future<void> read() async {
    state = await ChildStore.inMode(ref.read(databaseProvider));
  }

  Future<void> change(String? space) async {
    await ref.read(childStoreProvider).setMode(space);
    state = space;
  }
}

final childModeProvider = NotifierProvider<ChildModeNotifier, String?>(
  ChildModeNotifier.new,
);

final backupProvider = Provider<Backup>(
  (ref) => Backup(ref.watch(databaseProvider)),
);

/// Such as "Asia/Riyadh".
final zoneNameProvider = FutureProvider<String>(
  (ref) => ref.watch(phoneZoneProvider).name(),
);

final signInProvider = Provider<SignIn>(
  (ref) => FirebaseSignIn(googleId: ref.watch(appFactsProvider).googleClientId),
);

final cloudProvider = Provider<Cloud>(
  (ref) => CountingCloud(
    const FirestoreCloud(),
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final syncProvider = Provider<Sync>(
  (ref) => Sync(
    ref.watch(databaseProvider),
    cloud: ref.watch(cloudProvider),
    clock: ref.watch(clockProvider),
  ),
);

final accountWorkProvider = Provider<AccountWork>(
  (ref) => AccountWork(
    ref.watch(databaseProvider),
    signIn: ref.watch(signInProvider),
    sync: ref.watch(syncProvider),
  ),
);

final peopleStoreProvider = Provider<PeopleStore>(
  (ref) =>
      PeopleStore(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

/// Every plan with other people in it.
final plansProvider = StreamProvider<List<Plan>>(
  (ref) => ref.watch(peopleStoreProvider).watch(),
);

final sharingProvider = Provider<Sharing>(
  (ref) => Sharing(
    ref.watch(databaseProvider),
    cloud: ref.watch(cloudProvider),
    sync: ref.watch(syncProvider),
    clock: ref.watch(clockProvider),
  ),
);

final updateStoreProvider = Provider<UpdateStore>(
  (ref) =>
      UpdateStore(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

/// The daily updates of everyone, the newest day first.
final updatesProvider = StreamProvider<List<DailyUpdate>>(
  (ref) => ref.watch(updateStoreProvider).watch(),
);

final updateChoicesProvider = StreamProvider<UpdateChoices>(
  (ref) => ref.watch(updateStoreProvider).watchChoices(),
);

/// Who is signed in, or null for a guest.
final accountProvider = StreamProvider<Account?>(
  (ref) => AccountStore(ref.watch(databaseProvider)).watch(),
);

final syncStateProvider = StreamProvider<SyncState>(
  (ref) => AccountStore(ref.watch(databaseProvider)).watchState(),
);

final alarmsProvider = Provider<Alarms>((ref) => PhoneAlarms());

/// Whether any reminder was asked for.
final remindersWantedProvider = StreamProvider<bool>(
  (ref) => ReminderStore(ref.watch(databaseProvider)).watchAny(),
);

final reminderSyncProvider = Provider<ReminderSync>(
  (ref) => ReminderSync(
    ref.watch(databaseProvider),
    alarms: ref.watch(alarmsProvider),
    timers: ref.watch(timerStoreProvider),
    clock: ref.watch(clockProvider),
    zone: ref.watch(phoneZoneProvider),
  ),
);

final routineStoreProvider = Provider<RoutineStore>(
  (ref) => RoutineStore(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// The current moment in UTC. It moves every minute, and when the app comes
/// back to the front.
class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    void refresh() => state = clock.nowUtc();
    final timer = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref
      ..onDispose(timer.cancel)
      ..onDispose(lifecycle.dispose);
    return clock.nowUtc();
  }
}

final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

/// The person's date now. It changes only at the end of a day.
final todayProvider = Provider<Day>(
  (ref) => dayAt(
    ref.watch(nowProvider),
    ref.watch(phoneZoneProvider),
    dayEndsAt: ref.watch(dayEndsAtProvider),
  ),
);

/// Minutes after midnight that still belong to the day before.
final dayEndsAtProvider = Provider<int>(
  (ref) => ref.watch(currentSettingsProvider.select((s) => s.dayEndsAt)),
);

/// The first day of a week: Monday is 1 and Sunday is 7.
final firstWeekdayProvider = Provider<int>(
  (ref) => ref.watch(currentSettingsProvider.select((s) => s.firstWeekday)),
);

/// Minutes after midnight on the person's clock.
final minuteOfDayProvider = Provider<int>((ref) {
  final now = ref.watch(nowProvider);
  final zone = ref.watch(phoneZoneProvider);
  return minutesInto(dayAt(now, zone), now, zone);
});

final prayerStoreProvider = Provider<PrayerStore>(
  (ref) => PrayerStore(ref.watch(databaseProvider)),
);

final makeupStoreProvider = Provider<MakeupStore>(
  (ref) => MakeupStore(ref.watch(databaseProvider), ref.watch(dayLogProvider)),
);

final ramadanStoreProvider = Provider<RamadanStore>(
  (ref) => RamadanStore(
    ref.watch(databaseProvider),
    ref.watch(routineStoreProvider),
  ),
);

final dayNoteStoreProvider = Provider<DayNoteStore>(
  (ref) => DayNoteStore(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final milestoneStoreProvider = Provider<MilestoneStore>(
  (ref) => MilestoneStore(ref.watch(databaseProvider)),
);

final inboxStoreProvider = Provider<InboxStore>(
  (ref) =>
      InboxStore(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final inboxProvider = StreamProvider<List<InboxEntry>>(
  (ref) => ref.watch(inboxStoreProvider).watch(),
);

/// The private pause of prayers and fasts that runs now (P7).
final prayerPauseProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(pauseStoreProvider)
      .watch(ref.watch(todayProvider), onlyPrayers: true)
      .map((pause) => pause != null),
);

final _savedPrayerSettingsProvider = StreamProvider<PrayerSettings>(
  (ref) => ref.watch(prayerStoreProvider).watch(),
);

final prayerSettingsProvider = Provider<PrayerSettings>(
  (ref) =>
      ref.watch(_savedPrayerSettingsProvider).value ?? const PrayerSettings(),
);

/// Null until a city is chosen.
final prayerTimesProvider = Provider<PrayerTimes?>(
  (ref) => prayerTimesOf(ref.watch(prayerSettingsProvider)),
);

/// It changes at Fajr and at midnight, not every minute.
final prayerClockProvider = Provider<PrayerClock>(
  (ref) => PrayerClock.at(
    ref.watch(nowProvider),
    ref.watch(prayerSettingsProvider),
    ref.watch(prayerTimesProvider),
    today: ref.watch(todayProvider),
    zone: ref.watch(phoneZoneProvider),
  ),
);

/// Whether the person keeps any of the five prayers. What belongs to them is
/// invisible to everyone else.
final prayerPackProvider = StreamProvider<bool>(
  (ref) => ref.watch(prayerStoreProvider).watchIsOn(),
);
