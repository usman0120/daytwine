import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/hijri.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today and the six days before it.
const daysShown = 7;

final todayRoutinesProvider = StreamProvider<List<RoutineDays>>((ref) {
  final today = ref.watch(todayProvider);
  return watchRoutineDays(
    ref.watch(databaseProvider),
    from: today.addDays(1 - daysShown),
    to: today,
    today: today,
    prayers: ref.watch(prayerClockProvider),
  );
});

typedef DayRange = ({Day from, Day to});

/// The routines with their results in any part of the past or future.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final routineDaysProvider = StreamProvider.autoDispose
    .family<List<RoutineDays>, DayRange>(
      (ref, range) => watchRoutineDays(
        ref.watch(databaseProvider),
        from: range.from,
        to: range.to,
        today: ref.watch(todayProvider),
        prayers: ref.watch(prayerClockProvider),
      ),
    );

/// One circle of any day. Null when it is no longer due.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final todayRowProvider = Provider.autoDispose.family<TodayRow?, DaySlot>((
  ref,
  key,
) {
  final today = ref.watch(todayProvider);
  final isRecent = key.day <= today && key.day > today.addDays(-daysShown);
  final routines =
      ref
          .watch(
            isRecent
                ? todayRoutinesProvider
                : routineDaysProvider((from: key.day, to: key.day)),
          )
          .value ??
      const [];
  return rowsOn(key.day, routines).where((row) => row.key == key).firstOrNull;
});

/// An unknown colour can only come from a newer version of the app.
RoutineColour colourOf(RoutineDays routine) =>
    RoutineColour.values.asNameMap()[routine.colour] ?? RoutineColour.indigo;

/// The sky over the person's own city now (J5).
final skyProvider = Provider<Sky>((ref) {
  final now = ref.watch(minuteOfDayProvider);
  final day = ref.watch(prayerTimesProvider)?.on(ref.watch(todayProvider));
  return day == null
      ? Sky.at(now)
      : Sky.at(now, sunrise: day.sunrise, sunset: day.sunset);
});

/// The Hijri date of [day], for those who keep the prayers and want it (P4).
HijriDate? watchHijri(WidgetRef ref, Day day) {
  final settings = ref.watch(prayerSettingsProvider);
  return (ref.watch(prayerPackProvider).value ?? false) && settings.showHijri
      ? settings.hijriOf(day)
      : null;
}
