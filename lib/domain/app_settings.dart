import 'package:daytwine/domain/reminder_plan.dart';
import 'package:meta/meta.dart';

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
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && '${other.toJson()}' == '${toJson()}';

  @override
  int get hashCode => '${toJson()}'.hashCode;
}
