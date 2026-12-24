import 'dart:async';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/local_time.dart';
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

final dayLogProvider = Provider<DayLog>(
  (ref) => DayLog(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    zoneName: ref.watch(phoneZoneProvider).name,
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
  (ref) => dayAt(ref.watch(nowProvider), ref.watch(phoneZoneProvider)),
);

/// The first day of a week: Monday is 1 and Sunday is 7.
final firstWeekdayProvider = Provider<int>((ref) => DateTime.sunday);

/// Minutes after midnight on the person's clock.
final minuteOfDayProvider = Provider<int>((ref) {
  final now = ref.watch(nowProvider);
  final zone = ref.watch(phoneZoneProvider);
  return minutesInto(dayAt(now, zone), now, zone);
});
