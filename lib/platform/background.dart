import 'dart:ui';

import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_work.dart';
import 'package:daytwine/platform/phone_alarms.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

/// Android starts this when a button under a reminder is pressed. The app
/// does not open.
@pragma('vm:entry-point')
Future<void> reminderButtonPressed(NotificationResponse response) async {
  final tap = tapOf(response);
  if (tap?.button case final button?) {
    await _withApp(
      (app) => app.read(reminderWorkProvider).press(button, tap!.payload),
    );
  }
}

/// Android starts this once a day, and when the phone's time zone changes.
@pragma('vm:entry-point')
void backgroundJob() => Workmanager().executeTask((_, _) async {
  await _withApp((app) => app.read(reminderSyncProvider).run(fresh: true));
  return true;
});

Future<void> _withApp(Future<void> Function(ProviderContainer app) work) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final app = ProviderContainer();
  try {
    await work(app);
  } finally {
    app.dispose();
  }
}

/// Asks Android for the daily run.
Future<void> startDailyJob() async {
  await Workmanager().initialize(backgroundJob);
  await Workmanager().registerPeriodicTask(
    'replan',
    'replan',
    frequency: const Duration(days: 1),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}
