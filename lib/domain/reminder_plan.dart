import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:meta/meta.dart';

/// A reminder the person asked for, for one of a routine's times (R13).
@immutable
class ReminderRule {
  const ReminderRule({
    required this.slot,
    this.offset = 0,
    this.isImportant = false,
    this.every,
  });

  /// The last moment for a reminder that comes again and again.
  static const int lastRepeat = 21 * 60;

  final int slot;

  /// Minutes after the time of the slot, or before it when negative.
  final int offset;

  /// It makes a sound in quiet hours too.
  final bool isImportant;

  /// Minutes between reminders that go on until [lastRepeat]. Null is once.
  final int? every;

  @override
  bool operator ==(Object other) =>
      other is ReminderRule &&
      other.slot == slot &&
      other.offset == offset &&
      other.isImportant == isImportant &&
      other.every == every;

  @override
  int get hashCode => Object.hash(slot, offset, isImportant, every);
}

/// A part of the day, which may run past midnight.
typedef QuietHours = ({int from, int to});

bool isQuiet(QuietHours? quiet, int minutes) {
  if (quiet == null || quiet.from == quiet.to) return false;
  final (:from, :to) = quiet;
  return from < to
      ? minutes >= from && minutes < to
      : minutes >= from || minutes < to;
}

typedef ReminderSlot = ({String routineId, Day day, int slot});

/// One alarm to set on the phone.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.at,
    required this.day,
    required this.slots,
    this.isExact = false,
    this.isSilent = false,
    this.part = 0,
  });

  /// Which one it is of a reminder that comes several times a day.
  final int part;

  /// In UTC.
  final DateTime at;
  final Day day;

  /// More than one when several were put together. None asks to finish the
  /// day.
  final List<ReminderSlot> slots;

  /// Whether some minutes later is too late.
  final bool isExact;

  /// In quiet hours it arrives without a sound.
  final bool isSilent;

  bool get isFinish => slots.isEmpty;
}

/// A routine with the reminders that were chosen for it.
typedef RemindedRoutine = ({
  String id,
  DayJudge judge,
  List<ReminderRule> rules,
});

/// Which alarms the phone should hold now, the earliest first.
///
/// Whatever was done, skipped, excused or paused needs none. The [DayJudge]s
/// must know this week, so that "3 times a week" stops after three.
List<PlannedReminder> planReminders({
  required Iterable<RemindedRoutine> routines,
  required DateTime now,
  required Day today,
  required ZoneRules zone,
  required int firstWeekday,
  QuietHours? quiet,
  int? finishAt,
  bool finishedToday = false,
  bool grouped = true,
  int days = 7,
  int limit = 200,
  int dayEndsAt = 0,
  PrayerTimes? prayers,
}) {
  final single = <PlannedReminder>[];
  // Yesterday is closed, except for Isha before the next Fajr.
  for (var i = -1; i < days; i++) {
    final day = today.addDays(i);
    for (final routine in routines) {
      final judge = routine.judge;
      final version = judge.schedule.versionOn(day);
      if (version == null) continue;
      if (version.repeat case TimesPerWeek(:final times)
          when _doneInWeek(judge, day, firstWeekday) >= times) {
        continue;
      }
      final results = judge.resultOn(day).slots;
      for (final rule in routine.rules) {
        // The rule of a time that this version does not have.
        if (rule.slot >= results.length) continue;
        if (results[rule.slot].status != DayStatus.open) continue;
        final time = version.slots[rule.slot];
        final first = time.on(prayers?.on(day)) + rule.offset;
        for (final (part, minutes) in [
          first,
          if (rule.every case final every? when every > 0)
            for (
              var next = first + every;
              next <= ReminderRule.lastRepeat;
              next += every
            )
              next,
        ].indexed) {
          final at = momentPicked(day, minutes, zone, dayEndsAt: dayEndsAt);
          if (!at.isAfter(now)) continue;
          single.add(
            PlannedReminder(
              at: at,
              day: day,
              slots: [(routineId: routine.id, day: day, slot: rule.slot)],
              part: part,
              // "In the morning" may come some minutes later, and so may the
              // next glass of water.
              isExact:
                  rule.every == null &&
                  (time is! PartOfDay || rule.offset != 0),
              isSilent:
                  !rule.isImportant && isQuiet(quiet, minutes % (24 * 60)),
            ),
          );
        }
      }
    }
    if (finishAt != null && i >= 0 && !(finishedToday && i == 0)) {
      final at = momentPicked(day, finishAt, zone, dayEndsAt: dayEndsAt);
      if (at.isAfter(now)) {
        single.add(
          PlannedReminder(
            at: at,
            day: day,
            slots: const [],
            isSilent: isQuiet(quiet, finishAt),
          ),
        );
      }
    }
  }
  final all = grouped ? _together(single) : single;
  // The routine's own order decides between two of the same moment.
  final places = {for (final (i, plan) in all.indexed) plan: i};
  all.sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    return byTime != 0 ? byTime : places[a]!.compareTo(places[b]!);
  });
  return all.take(limit).toList();
}

int _doneInWeek(DayJudge judge, Day day, int firstWeekday) {
  final start = day.weekStart(firstWeekday);
  var done = 0;
  for (var i = 0; i < 7; i++) {
    if (judge.resultOn(start.addDays(i)).status == DayStatus.done) done++;
  }
  return done;
}

/// Three or more at the same moment become one.
List<PlannedReminder> _together(List<PlannedReminder> single) {
  final groups = <(DateTime, bool), List<PlannedReminder>>{};
  for (final plan in single) {
    groups.putIfAbsent((plan.at, plan.isSilent), () => []).add(plan);
  }
  return [
    for (final MapEntry(key: (at, isSilent), value: plans) in groups.entries)
      if (plans.where((p) => !p.isFinish).toList() case final routines
          when routines.length >= 3) ...[
        PlannedReminder(
          at: at,
          day: routines.first.day,
          slots: [for (final plan in routines) ...plan.slots],
          isExact: routines.any((p) => p.isExact),
          isSilent: isSilent,
        ),
        ...plans.where((p) => p.isFinish),
      ] else
        ...plans,
  ];
}
