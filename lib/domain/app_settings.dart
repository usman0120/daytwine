import 'package:daytwine/domain/reminder_plan.dart';
import 'package:meta/meta.dart';

enum ThemeChoice { system, light, dark }

/// Choices about the app itself. They stay on this phone.
@immutable
class AppSettings {
  const AppSettings({
    this.sound = true,
    this.vibration = true,
    this.groupReminders = true,
    this.quietAtNight = true,
    this.quietFrom = 23 * 60,
    this.quietTo = 5 * 60,
    this.finishReminder = false,
    this.finishAt = 21 * 60,
    this.hideReminderText = false,
    this.askedForExactTime = false,
    this.started = false,
    this.language,
    this.theme = ThemeChoice.system,
    this.accent = 'petrol',
    this.largerText = false,
    this.lessMotion = false,
    this.firstWeekday = DateTime.sunday,
    this.use24Hours,
    this.dayEndsAt = 0,
  });

  /// What is missing or damaged gets its usual value, so an older or newer
  /// version of the app can read it too.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const usual = AppSettings();
    T read<T extends Object>(String key, T fallback) => switch (json[key]) {
      final T value => value,
      _ => fallback,
    };
    int minutes(String key, int fallback) {
      final value = read(key, fallback);
      return value >= 0 && value < 24 * 60 ? value : fallback;
    }

    return AppSettings(
      sound: read('sound', usual.sound),
      vibration: read('vibration', usual.vibration),
      groupReminders: read('groupReminders', usual.groupReminders),
      quietAtNight: read('quietAtNight', usual.quietAtNight),
      quietFrom: minutes('quietFrom', usual.quietFrom),
      quietTo: minutes('quietTo', usual.quietTo),
      finishReminder: read('finishReminder', usual.finishReminder),
      finishAt: minutes('finishAt', usual.finishAt),
      hideReminderText: read('hideReminderText', usual.hideReminderText),
      askedForExactTime: read('askedForExactTime', usual.askedForExactTime),
      started: read('started', usual.started),
      use24Hours: switch (json['use24Hours']) {
        final bool value => value,
        _ => null,
      },
      dayEndsAt: switch (minutes('dayEndsAt', usual.dayEndsAt)) {
        final value when value <= latestDayEnd => value,
        _ => usual.dayEndsAt,
      },
      language: switch (json['language']) {
        final String code => code,
        _ => null,
      },
      theme: ThemeChoice.values.asNameMap()[json['theme']] ?? usual.theme,
      accent: read('accent', usual.accent),
      largerText: read('largerText', usual.largerText),
      lessMotion: read('lessMotion', usual.lessMotion),
      firstWeekday: switch (read('firstWeekday', usual.firstWeekday)) {
        final day
            when const {
              DateTime.monday,
              DateTime.saturday,
              DateTime.sunday,
            }.contains(day) =>
          day,
        _ => usual.firstWeekday,
      },
    );
  }

  final bool sound;
  final bool vibration;
  final bool groupReminders;
  final bool quietAtNight;

  /// Minutes after midnight, as are the other times here.
  final int quietFrom;
  final int quietTo;

  /// An evening reminder to finish the day. Off until chosen (R13).
  final bool finishReminder;
  final int finishAt;

  /// Hides names on the lock screen.
  final bool hideReminderText;

  /// The question about exact times is asked only once.
  final bool askedForExactTime;

  /// The first-use screens are behind.
  final bool started;

  /// Such as `ur`. Null follows the phone.
  final String? language;
  final ThemeChoice theme;

  /// A name from the accents in `design/tokens.json`.
  final String accent;
  final bool largerText;
  final bool lessMotion;

  /// Monday is 1. A week starts on Saturday, Sunday or Monday.
  final int firstWeekday;

  /// Null follows the phone.
  final bool? use24Hours;

  /// Minutes after midnight that still belong to the day before.
  final int dayEndsAt;

  static const int latestDayEnd = 5 * 60;

  /// When the evening ends: the start of the quiet hours. Whoever sleeps
  /// after midnight gets the last hour of the day.
  int get bedtime => quietFrom >= 18 * 60 ? quietFrom : 23 * 60;

  QuietHours? get quietHours =>
      quietAtNight ? (from: quietFrom, to: quietTo) : null;

  Map<String, Object?> toJson() => {
    'sound': sound,
    'vibration': vibration,
    'groupReminders': groupReminders,
    'quietAtNight': quietAtNight,
    'quietFrom': quietFrom,
    'quietTo': quietTo,
    'finishReminder': finishReminder,
    'finishAt': finishAt,
    'hideReminderText': hideReminderText,
    'askedForExactTime': askedForExactTime,
    'started': started,
    'language': language,
    'theme': theme.name,
    'accent': accent,
    'largerText': largerText,
    'lessMotion': lessMotion,
    'firstWeekday': firstWeekday,
    'use24Hours': use24Hours,
    'dayEndsAt': dayEndsAt,
  };

  AppSettings copyWith({
    bool? sound,
    bool? vibration,
    bool? groupReminders,
    bool? quietAtNight,
    int? quietFrom,
    int? quietTo,
    bool? finishReminder,
    int? finishAt,
    bool? hideReminderText,
    bool? askedForExactTime,
    bool? started,
    String? language,
    ThemeChoice? theme,
    String? accent,
    bool? largerText,
    bool? lessMotion,
    int? firstWeekday,
    bool? use24Hours,
    int? dayEndsAt,
  }) => AppSettings(
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    groupReminders: groupReminders ?? this.groupReminders,
    quietAtNight: quietAtNight ?? this.quietAtNight,
    quietFrom: quietFrom ?? this.quietFrom,
    quietTo: quietTo ?? this.quietTo,
    finishReminder: finishReminder ?? this.finishReminder,
    finishAt: finishAt ?? this.finishAt,
    hideReminderText: hideReminderText ?? this.hideReminderText,
    askedForExactTime: askedForExactTime ?? this.askedForExactTime,
    started: started ?? this.started,
    language: language ?? this.language,
    theme: theme ?? this.theme,
    accent: accent ?? this.accent,
    largerText: largerText ?? this.largerText,
    lessMotion: lessMotion ?? this.lessMotion,
    firstWeekday: firstWeekday ?? this.firstWeekday,
    use24Hours: use24Hours ?? this.use24Hours,
    dayEndsAt: dayEndsAt ?? this.dayEndsAt,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && '${other.toJson()}' == '${toJson()}';

  @override
  int get hashCode => '${toJson()}'.hashCode;
}
