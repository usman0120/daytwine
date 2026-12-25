import 'package:flutter/foundation.dart';

/// A button under a reminder.
enum AlarmButton { done, later, start }

/// What a reminder says and does.
@immutable
class AlarmContent {
  const AlarmContent({
    required this.title,
    required this.body,
    required this.payload,
    this.buttons = const [],
    this.isExact = false,
    this.isSilent = false,
    this.hidesText = false,
  });

  final String title;
  final String body;

  /// Comes back when the reminder or one of its buttons is tapped.
  final String payload;
  final List<(AlarmButton, String)> buttons;
  final bool isExact;
  final bool isSilent;

  /// Only the app's name shows on the lock screen.
  final bool hidesText;
}

/// What was tapped: a button, or null for the reminder itself.
typedef AlarmTap = ({AlarmButton? button, String payload});

/// How reminders sound, and what Android calls that in its settings.
typedef AlarmStyle = ({
  bool sound,
  bool vibration,
  String name,
  String silentName,
});

/// Reminders on this phone. Tests use their own.
abstract interface class Alarms {
  /// Taps that arrive while the app is open.
  Stream<AlarmTap> get taps;

  /// Runs once a day when the app is closed.
  Future<void> startDailyJob();

  /// Lets the account be synced while the app is closed, or stops that.
  Future<void> setSyncJob({required bool isOn});

  /// Sends what waits as soon as there is a connection.
  Future<void> sendWhenOnline();

  /// Wakes the app at [at] to send the daily update, or never.
  Future<void> setUpdateJob(DateTime? at);

  Future<void> set(int id, DateTime at, AlarmContent content, AlarmStyle style);

  /// Takes away a reminder that waits, or one that is on the screen.
  Future<void> cancel(int id);

  /// Whether the person lets this app show anything.
  Future<bool> areAllowed();
  Future<bool> askToAllow();

  /// Whether a reminder can come at its exact minute.
  Future<bool> areExact();
  Future<void> askForExact();

  /// Whether Android may stop this app to save battery.
  Future<bool> isBatteryLimited();
  Future<void> openBatterySettings();
  Future<void> openReminderSettings();

  /// The payload of the reminder that opened the app, if one did.
  Future<String?> openedBy();
}
