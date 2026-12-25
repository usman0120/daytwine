import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The parts of the sentence "I'll do it once every day any time".
class DraftWords {
  DraftWords.of(BuildContext context)
    : _text = AppText.of(context),
      _material = MaterialLocalizations.of(context),
      _use24Hours = MediaQuery.alwaysUse24HourFormatOf(context);

  final AppText _text;
  final MaterialLocalizations _material;
  final bool _use24Hours;

  String amount(RoutineDraft draft) => switch (draft.kind) {
    TrackingKind.tick => _text.once,
    TrackingKind.count => switch (draft.unit) {
      null || '' when draft.target == draft.target.roundToDouble() =>
        _text.amountTimes(draft.target.round()),
      final unit => _text.amountWithUnit(
        numberText(_text, draft.target),
        unitName(_text, unit ?? _text.unitTimes),
      ),
    },
    TrackingKind.timer => _text.forMinutes(draft.target.round()),
    TrackingKind.clock => _text.untilTime(clock(draft.target.round())),
    TrackingKind.steps => _text.countSteps(draft.writtenSteps.length),
    TrackingKind.rating => _text.withRating,
  };

  String repeat(RepeatRule rule) => switch (rule) {
    Daily() => _text.everyDay,
    Weekdays(:final days) =>
      days.length == 5 && !days.contains(6) && !days.contains(7)
          ? _text.onWeekdays
          : _text.repeatOnDays(days.map(weekday).join(_text.listComma)),
    TimesPerWeek(:final times) => _text.repeatTimesAWeek(times),
    EveryNDays(:final days) => _text.repeatEveryDays(days),
    Monthly(:final dayOfMonth) => _text.repeatMonthly(dayOfMonth),
    Yearly(:final month, :final day) => _text.repeatYearly(
      // 2028 has every date, 29 February too.
      DateFormat('d MMMM', _text.localeName).format(DateTime(2028, month, day)),
    ),
    Once(:final day) => _text.repeatOnce(dateText(_text, day)),
  };

  String times(List<SlotTime> slots) => slots
      .map(
        (slot) => switch (slot) {
          AnyTime() => _text.anyTimeInSentence,
          PartOfDay(part: DayPart.morning) => _text.inTheMorning,
          PartOfDay(part: DayPart.noon) => _text.atNoon,
          PartOfDay(part: DayPart.afternoon) => _text.inTheAfternoon,
          PartOfDay(part: DayPart.evening) => _text.inTheEvening,
          ExactTime(:final minutes) => _text.atTime(clock(minutes)),
          PrayerTied(:final prayer, :final offset) => switch (offset) {
            0 => _text.atPrayer(prayerName(_text, prayer)),
            > 0 => _text.afterPrayer(offset, prayerName(_text, prayer)),
            _ => _text.beforePrayer(-offset, prayerName(_text, prayer)),
          },
        },
      )
      .join(_text.listComma);

  /// One line for a list, such as "20 minutes, on weekdays, at 7:00 PM".
  String summary(RoutineDraft draft) {
    final said = [
      // "Once" says little beside "every day".
      if (draft.kind != TrackingKind.tick) amount(draft),
      if (draft.kind == TrackingKind.tick || draft.repeat is! Daily)
        repeat(draft.repeat),
      times(draft.timesInOrder),
    ].join(_text.listComma);
    return '${said[0].toUpperCase()}${said.substring(1)}';
  }

  String clock(int minutes) =>
      clockText(_material, minutes, use24Hours: _use24Hours);

  /// Monday is 1. The short name, such as "Mon".
  String weekday(int day) => DateFormat.E(
    _text.localeName,
    // 1 January 2024 was a Monday.
  ).format(DateTime(2024, 1, day));
}
