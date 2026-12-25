import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart'
    show BuildContext, MaterialLocalizations, MediaQuery;

/// The small line under a routine's name.
class RowText {
  const RowText(
    this._text,
    this._material, {
    required this.zone,
    required this.use24Hours,
    this.dayEndsAt = 0,
    this.now,
  });

  RowText.of(
    BuildContext context,
    ZoneRules zone, {
    int dayEndsAt = 0,
    DateTime? now,
  }) : this(
         AppText.of(context),
         MaterialLocalizations.of(context),
         zone: zone,
         use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
         dayEndsAt: dayEndsAt,
         now: now,
       );

  final AppText _text;
  final MaterialLocalizations _material;
  final ZoneRules zone;
  final bool use24Hours;

  /// Minutes after midnight that still belong to the day before.
  final int dayEndsAt;

  /// The moment in UTC, to say until when a prayer can be prayed.
  final DateTime? now;

  RowText at(DateTime moment) => RowText(
    _text,
    _material,
    zone: zone,
    use24Hours: use24Hours,
    dayEndsAt: dayEndsAt,
    now: moment,
  );

  /// The name of a row. Only Friday prayer has another one on its day.
  String title(TodayRow row) => row.isJumuah ? _text.jumuah : row.routine.title;

  String detail(TodayRow row, {required bool isToday, FocusTimer? timer}) =>
      switch (row.result.status) {
        _ when timer != null =>
          timer.isRunning ? _text.timerRunning : _text.timerPaused,
        DayStatus.done =>
          isToday || row.routine.prayer != null ? _done(row) : _text.done2,
        DayStatus.excused || DayStatus.skipped => _text.excused,
        DayStatus.paused => _text.paused,
        DayStatus.missed => _text.missed,
        DayStatus.partlyDone => _progress(row) ?? _text.missed,
        DayStatus.free => switch (row.version.repeat) {
          TimesPerWeek(:final times) => _text.timesAWeek(times),
          _ => _text.anyTimeToday,
        },
        DayStatus.open || DayStatus.unknown || DayStatus.notDue => _open(row),
      };

  /// What the log sheet says under the name, if there is something to add to
  /// its buttons.
  String? sheetLine(TodayRow row) {
    final said = switch (row.kind) {
      _ when row.result.status == DayStatus.excused => _text.excused,
      TrackingKind.count ||
      TrackingKind.timer ||
      TrackingKind.steps => _progress(row),
      TrackingKind.tick ||
      TrackingKind.clock ||
      TrackingKind.rating => row.result.addedLater ? _done(row) : null,
    };
    return said != null && row.result.addedLater
        ? _text.twoDetails(said, _text.addedLater)
        : said;
  }

  String quickLabel(TodayRow row) => '+${number(row.routine.quickAmount)}';

  /// When it was done. A past day corrected today has no time of its own.
  String? doneTime(TodayRow row) {
    final doneAt = row.isDone ? row.result.doneAt : null;
    return doneAt == null ||
            (dayAt(doneAt, zone, dayEndsAt: dayEndsAt) != row.key.day &&
                // Isha belongs to the day it began on.
                !(row.routine.prayer == Prayer.isha &&
                    _howPrayed(row) != PrayedHow.late))
        ? null
        : _clock(doneAt);
  }

  String _done(TodayRow row) {
    final at = doneTime(row);
    return switch (row.kind) {
      TrackingKind.count => _progress(row)!,
      TrackingKind.timer => _text.countMinutes(row.result.amount.round()),
      TrackingKind.steps =>
        at == null ? _progress(row)! : _text.twoDetails(_progress(row)!, at),
      TrackingKind.tick || TrackingKind.clock || TrackingKind.rating =>
        at == null
            ? _text.done2
            : row.routine.prayer == null
            ? _text.doneAtTime(at)
            : switch (_howPrayed(row)) {
                PrayedHow.late => _text.prayedLateAt(at),
                PrayedHow.inCongregation => _text.prayedInCongregationAt(at),
                PrayedHow.onTime => _text.prayedAt(at),
              },
    };
  }

  /// Without a city nobody can say what is late.
  PrayedHow _howPrayed(TodayRow row) {
    final (day, at) = (row.prayerDay, row.result.doneAt);
    final together = row.result.inCongregation;
    return day == null || at == null
        ? (together ? PrayedHow.inCongregation : PrayedHow.onTime)
        : prayedHow(
            row.routine.prayer!,
            day,
            minutesInto(row.key.day, at, zone),
            inCongregation: together,
          );
  }

  /// Whether a prayer can be prayed at that moment.
  bool isPrayerTime(TodayRow row) => _until(row) != null;

  /// "Until 5:38 PM", while a prayer can be prayed.
  String? _until(TodayRow row) {
    final (prayer, day, now) = (row.routine.prayer, row.prayerDay, this.now);
    if (prayer == null || day == null || now == null) return null;
    final minutes = minutesInto(row.key.day, now, zone);
    return minutes >= day.of(prayer) && minutes < day.endOf(prayer)
        ? _text.quietToTime(clock(day.endOf(prayer) % (24 * 60)))
        : null;
  }

  String _open(TodayRow row) {
    if (_until(row) case final until?) return until;
    final goal = switch (row.kind) {
      TrackingKind.count => _progress(row),
      TrackingKind.timer =>
        _progress(row) ?? _text.countMinutes(row.version.target.round()),
      TrackingKind.steps =>
        _progress(row) ?? _text.countSteps(row.version.steps.length),
      TrackingKind.clock => _text.byTime(clock(row.version.target.round())),
      TrackingKind.tick || TrackingKind.rating => null,
    };
    final time = switch (row.time) {
      AnyTime() => null,
      PartOfDay(part: DayPart.morning) => _text.morning,
      PartOfDay(part: DayPart.noon) => _text.noon,
      PartOfDay(part: DayPart.afternoon) => _text.afternoon,
      PartOfDay(part: DayPart.evening) => _text.evening,
      ExactTime() || PrayerTied() => clock(row.minutes % (24 * 60)),
    };
    if (goal == null) return time ?? _text.anyTimeToday;
    return time == null || row.kind == TrackingKind.clock
        ? goal
        : _text.twoDetails(goal, time);
  }

  /// "6 of 10 glasses", or null when there is nothing to count yet.
  String? _progress(TodayRow row) {
    final amount = row.result.amount;
    final done = number(amount);
    final target = number(row.result.target);
    switch (row.kind) {
      case TrackingKind.count:
        return countText(_text, amount, row.result.target, row.routine.unit);
      case TrackingKind.timer:
        return amount > 0 ? _text.ofMinutes(done, target) : null;
      case TrackingKind.steps:
        return amount > 0 ? _text.ofSteps(done, target) : null;
      case TrackingKind.tick || TrackingKind.clock || TrackingKind.rating:
        return null;
    }
  }

  String number(double value) =>
      NumberFormat.decimalPattern(_text.localeName).format(value);

  /// The time of a moment on the clock of its zone.
  String clockAt(DateTime utc) => _clock(utc)!;

  String? _clock(DateTime? utc) {
    if (utc == null) return null;
    final wall = utc.add(zone.offsetAt(utc));
    return clock(wall.hour * 60 + wall.minute);
  }

  /// The time so many minutes after midnight.
  String clock(int minutes) =>
      clockText(_material, minutes, use24Hours: use24Hours);
}
