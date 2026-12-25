import 'dart:async';

import 'package:daytwine/platform/alarms.dart';
import 'package:daytwine/platform/background.dart' as background;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

AlarmTap? tapOf(NotificationResponse response) => switch (response.payload) {
  null || '' => null,
  final payload => (
    button: AlarmButton.values.asNameMap()[response.actionId],
    payload: payload,
  ),
};

/// Reminders through Android's own alarms, so they need no internet.
class PhoneAlarms implements Alarms {
  static const _phone = MethodChannel('daytwine/phone');

  final _taps = StreamController<AlarmTap>.broadcast();
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  AndroidFlutterLocalNotificationsPlugin get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  Future<void> _start() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
    onDidReceiveNotificationResponse: (response) {
      if (tapOf(response) case final tap?) _taps.add(tap);
    },
    onDidReceiveBackgroundNotificationResponse:
        background.reminderButtonPressed,
  );

  @override
  Stream<AlarmTap> get taps => _taps.stream;

  @override
  Future<void> startDailyJob() => background.startDailyJob();

  @override
  Future<void> setSyncJob({required bool isOn}) =>
      background.setSyncJob(isOn: isOn);

  @override
  Future<void> sendWhenOnline() => background.sendWhenOnline();

  @override
  Future<void> setUpdateJob(DateTime? at) => background.setUpdateJob(at);

  @override
  Future<void> set(
    int id,
    DateTime at,
    AlarmContent content,
    AlarmStyle style,
  ) async {
    await _start();
    final silent = content.isSilent || (!style.sound && !style.vibration);
    // Android fixes the sound of a channel when it is made, so every kind of
    // sound has its own.
    final channel = silent
        ? 'reminders_silent'
        : 'reminders${style.sound ? '_sound' : ''}'
              '${style.vibration ? '_vibration' : ''}';
    await _android.zonedSchedule(
      id: id,
      title: content.title,
      body: content.body,
      payload: content.payload,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      scheduleMode: content.isExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: AndroidNotificationDetails(
        channel,
        silent ? style.silentName : style.name,
        importance: silent ? Importance.low : Importance.high,
        priority: silent ? Priority.low : Priority.high,
        playSound: !silent && style.sound,
        enableVibration: !silent && style.vibration,
        category: AndroidNotificationCategory.reminder,
        visibility: content.hidesText
            ? NotificationVisibility.private
            : NotificationVisibility.public,
        actions: [
          for (final (button, label) in content.buttons)
            AndroidNotificationAction(
              button.name,
              label,
              showsUserInterface: button == AlarmButton.start,
            ),
        ],
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _start();
    await _plugin.cancel(id: id);
  }

  @override
  Future<bool> areAllowed() async =>
      await _android.areNotificationsEnabled() ?? false;

  @override
  Future<bool> askToAllow() async {
    if (await areAllowed()) return true;
    return await _android.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> areExact() async =>
      await _android.canScheduleExactNotifications() ?? false;

  @override
  Future<void> askForExact() => _android.requestExactAlarmsPermission();

  @override
  Future<bool> isBatteryLimited() async =>
      await _phone.invokeMethod<bool>('isBatteryLimited') ?? false;

  @override
  Future<void> openBatterySettings() =>
      _phone.invokeMethod('openBatterySettings');

  @override
  Future<void> openReminderSettings() =>
      _phone.invokeMethod('openReminderSettings');

  @override
  Future<String?> openedBy() async {
    await _start();
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch == null || !launch.didNotificationLaunchApp) return null;
    return launch.notificationResponse?.payload;
  }
}
