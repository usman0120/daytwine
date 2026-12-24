import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/domain/day.dart';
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
