import 'package:daytwine/domain/day.dart';

/// What a time zone must answer. The real zones live outside the domain.
abstract interface class ZoneRules {
  /// Local time minus UTC at the moment [utc].
  Duration offsetAt(DateTime utc);
}

/// The UTC moment when a clock in [zone] shows [minutes] after midnight on
/// [day].
///
/// When clocks change, a time that does not exist moves to the next valid
/// minute, and a time that happens twice gives its first moment.
DateTime momentOf(Day day, int minutes, ZoneRules zone) {
  final wall = DateTime.utc(day.year, day.month, day.day, 0, minutes);
  // The offsets on both sides of any change near this time. No offset is
  // larger than 14 hours, but a date-line change can move the clock by 24.
  const reach = Duration(hours: 38);
  var before = wall.subtract(reach);
  var after = wall.add(reach);
  final moments = [
    for (final offset in {zone.offsetAt(before), zone.offsetAt(after)})
      if (zone.offsetAt(wall.subtract(offset)) == offset) wall.subtract(offset),
  ]..sort();
  if (moments.isNotEmpty) return moments.first;

  // The clock jumps over this time. Find the minute of the jump.
  final oldOffset = zone.offsetAt(before);
  while (after.difference(before) > const Duration(minutes: 1)) {
    final half = after.difference(before).inMinutes ~/ 2;
    final middle = before.add(Duration(minutes: half));
    if (zone.offsetAt(middle) == oldOffset) {
      before = middle;
    } else {
      after = middle;
    }
  }
  return after;
}

/// The doer's day at the moment [utc].
///
/// [dayEndsAt] is minutes after midnight, for people who sleep late.
Day dayAt(DateTime utc, ZoneRules zone, {int dayEndsAt = 0}) {
  final wall = utc
      .add(zone.offsetAt(utc))
      .subtract(Duration(minutes: dayEndsAt));
  return Day(wall.year, wall.month, wall.day);
}

/// Minutes on the clock since [day] began. It passes 1440 after midnight.
int minutesInto(Day day, DateTime utc, ZoneRules zone) => utc
    .add(zone.offsetAt(utc))
    .difference(DateTime.utc(day.year, day.month, day.day))
    .inMinutes;

/// The moment meant by picking the clock time [minutes] for [day].
///
/// For "asleep by 11 PM", half past midnight is the night after [day], not
/// the morning before. [clockTarget] is that routine's target, if it has one.
DateTime momentPicked(
  Day day,
  int minutes,
  ZoneRules zone, {
  double? clockTarget,
  int dayEndsAt = 0,
}) {
  const halfDay = 12 * 60;
  final nextMorning =
      (minutes >= 0 && minutes < dayEndsAt) ||
      clockTarget != null && clockTarget - minutes > halfDay;
  return momentOf(day, nextMorning ? minutes + 2 * halfDay : minutes, zone);
}
