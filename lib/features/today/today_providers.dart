import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today and the six days before it.
const daysShown = 7;

final todayRoutinesProvider = StreamProvider<List<RoutineDays>>((ref) {
  final today = ref.watch(todayProvider);
  return watchRoutineDays(
    ref.watch(databaseProvider),
    from: today.addDays(1 - daysShown),
    today: today,
  );
});

/// One circle of the last days. Null when it is no longer due.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final todayRowProvider = Provider.autoDispose.family<TodayRow?, DaySlot>((
  ref,
  key,
) {
  final routines = ref.watch(todayRoutinesProvider).value ?? const [];
  return rowsOn(key.day, routines).where((row) => row.key == key).firstOrNull;
});

/// An unknown colour can only come from a newer version of the app.
RoutineColour colourOf(RoutineDays routine) =>
    RoutineColour.values.asNameMap()[routine.colour] ?? RoutineColour.indigo;
