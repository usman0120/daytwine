import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/local_time.dart';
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
  });

  RowText.of(BuildContext context, ZoneRules zone)
    : this(
        AppText.of(context),
        MaterialLocalizations.of(context),
        zone: zone,
        use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  final AppText _text;
  final MaterialLocalizations _material;
  final ZoneRules zone;
  final bool use24Hours;

  String detail(TodayRow row, {required bool isToday, FocusTimer? timer}) =>
      switch (row.result.status) {
        _ when timer != null =>
          timer.isRunning ? _text.timerRunning : _text.timerPaused,
        DayStatus.done => isToday ? _done(row) : _text.done2,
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
    return doneAt == null || dayAt(doneAt, zone) != row.key.day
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
            : row.routine.isPrayer
            ? _text.prayedAt(at)
            : _text.doneAtTime(at),
    };
  }

  String _open(TodayRow row) {
    final goal = switch (row.kind) {
      TrackingKind.count => _progress(row),
      TrackingKind.timer =>
        _progress(row) ?? _text.countMinutes(row.version.target.round()),
      TrackingKind.steps =>
        _progress(row) ?? _text.countSteps(row.version.steps.length),
      TrackingKind.clock => _text.byTime(_minutes(row.version.target.round())),
      TrackingKind.tick || TrackingKind.rating => null,
    };
    final time = switch (row.time) {
      AnyTime() => null,
      PartOfDay(part: DayPart.morning) => _text.morning,
      PartOfDay(part: DayPart.noon) => _text.noon,
      PartOfDay(part: DayPart.afternoon) => _text.afternoon,
      PartOfDay(part: DayPart.evening) => _text.evening,
      ExactTime(:final minutes) => _minutes(minutes),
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
        final unit = row.routine.unit;
        return switch (unit) {
          null || '' => _text.ofAmount(done, target),
          // Known units have their own words in every language.
          'glasses' when amount == amount.roundToDouble() => _text.ofGlasses(
            amount.round(),
            row.result.target.round(),
          ),
          'meals' => _text.ofMeals(done, target),
          'pages' => _text.ofPages(done, target),
          'hours' => _text.ofHours(done, target),
          _ => _text.ofUnit(done, target, unitName(_text, unit)),
        };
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

  String? _clock(DateTime? utc) {
    if (utc == null) return null;
    final wall = utc.add(zone.offsetAt(utc));
    return _minutes(wall.hour * 60 + wall.minute);
  }

  String _minutes(int minutes) =>
      clockText(_material, minutes, use24Hours: use24Hours);
}
