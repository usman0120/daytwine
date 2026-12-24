import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/hijri.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialLocalizations, TimeOfDay;

/// A time of day such as "6:00 PM" or "18:00".
///
/// Not from `intl`, which writes Urdu times with a bare "a" and "p".
String clockText(
  MaterialLocalizations material,
  int minutes, {
  required bool use24Hours,
}) => material
    .formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
      alwaysUse24HourFormat: use24Hours,
    )
    // One kind of space, which keeps "6:00 PM" together on one line.
    .replaceAll(RegExp('[ \u202f]'), '\u00a0');

/// The units the app can translate. Anything else is the person's own word.
const knownUnits = ['glasses', 'ml', 'pages', 'meals', 'hours'];

String unitName(AppText text, String unit) => switch (unit) {
  'glasses' => text.unitGlasses,
  'ml' => text.unitMl,
  'pages' => text.unitPages,
  'meals' => text.unitMeals,
  'hours' => text.unitHours,
  _ => unit,
};

/// Such as "29 January 2027", or "29 January" without the year.
String dateText(AppText text, Day day, {bool withYear = true}) => DateFormat(
  withYear ? 'd MMMM y' : 'd MMMM',
  text.localeName,
).format(DateTime.utc(day.year, day.month, day.day));

/// Such as "18 to 24 January".
String daysText(AppText text, Day from, Day to) => text.twoDays(
  from.month == to.month
      ? '${from.day}'
      : dateText(text, from, withYear: false),
  dateText(text, to, withYear: false),
);

String numberText(AppText text, double value) =>
    NumberFormat.decimalPattern(text.localeName).format(value);

/// Such as "Tuesday 26 January".
String longDateText(AppText text, Day day) => _date(text, 'EEEE d MMMM', day);

/// Such as "Tue".
String weekdayText(AppText text, Day day) => _date(text, 'E', day);

/// Such as "Jan".
String shortMonthText(AppText text, Day day) => _date(text, 'MMM', day);

/// Such as "January 2027".
String monthText(AppText text, Day day) => _date(text, 'MMMM y', day);

String _date(AppText text, String pattern, Day day) => DateFormat(
  pattern,
  text.localeName,
).format(DateTime.utc(day.year, day.month, day.day));

/// Such as "Sunday".
String fullWeekdayText(AppText text, Day day) => _date(text, 'EEEE', day);

/// Such as "6 of 10 glasses".
String countText(AppText text, double amount, double target, String? unit) {
  final done = numberText(text, amount);
  final all = numberText(text, target);
  return switch (unit) {
    null || '' => text.ofAmount(done, all),
    // Known units have their own words in every language.
    'glasses' when amount == amount.roundToDouble() => text.ofGlasses(
      amount.round(),
      target.round(),
    ),
    'meals' => text.ofMeals(done, all),
    'pages' => text.ofPages(done, all),
    'hours' => text.ofHours(done, all),
    _ => text.ofUnit(done, all, unitName(text, unit)),
  };
}

/// Such as "1 hour 36 minutes".
String minutesText(AppText text, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return text.countMinutes(rest);
  return rest == 0
      ? text.countHours(hours)
      : text.hoursAndMinutes(text.countHours(hours), text.countMinutes(rest));
}

String prayerName(AppText text, Prayer prayer) => switch (prayer) {
  Prayer.fajr => text.fajr,
  Prayer.dhuhr => text.dhuhr,
  Prayer.asr => text.asr,
  Prayer.maghrib => text.maghrib,
  Prayer.isha => text.isha,
};

/// Such as "Shaban 1448".
String hijriMonthText(AppText text, HijriDate date) =>
    '${switch (date.month) {
      1 => text.hijriMonth1,
      2 => text.hijriMonth2,
      3 => text.hijriMonth3,
      4 => text.hijriMonth4,
      5 => text.hijriMonth5,
      6 => text.hijriMonth6,
      7 => text.hijriMonth7,
      8 => text.hijriMonth8,
      9 => text.ramadan,
      10 => text.hijriMonth10,
      11 => text.hijriMonth11,
      _ => text.hijriMonth12,
    }} ${date.year}';

/// Such as "18 Shaban 1448".
String hijriText(AppText text, HijriDate date) =>
    '${date.day} ${hijriMonthText(text, date)}';

/// Such as "Rajab 1448, Shaban 1448" for one month of the calendar.
String hijriMonths(AppText text, HijriDate first, HijriDate? last) =>
    last == null || (last.month == first.month && last.year == first.year)
    ? hijriMonthText(text, first)
    : text.timeRange(hijriMonthText(text, first), hijriMonthText(text, last));

/// Such as "5 minutes ago".
String agoText(AppText text, Duration passed) => switch (passed) {
  Duration(inMinutes: < 1) => text.momentAgo,
  Duration(inHours: < 1) => text.longMinutesAgo(passed.inMinutes),
  Duration(inDays: < 1) => text.longHoursAgo(passed.inHours),
  _ => text.longDaysAgo(passed.inDays),
};
