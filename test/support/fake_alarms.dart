import 'dart:async';

import 'package:daytwine/platform/alarms.dart';

/// Alarms that only remember what they were told.
class FakeAlarms implements Alarms {
  FakeAlarms({this.allowed = true, this.exact = true, this.battery = false});

  bool allowed;
  bool exact;

  /// Whether Android may stop the app.
  bool battery;

  /// What the person answers when asked.
  bool answer = true;
  String? launch;

  final waiting = <int, (DateTime, AlarmContent)>{};
  final asked = <String>[];
  int sets = 0;
  int cancels = 0;
  final _taps = StreamController<AlarmTap>.broadcast();

  void tap(AlarmTap tap) => _taps.add(tap);

  List<String> get titles => [
    for (final (_, content) in _inOrder) content.title,
  ];

  List<DateTime> get times => [for (final (at, _) in _inOrder) at];

  List<(DateTime, AlarmContent)> get _inOrder =>
      waiting.values.toList()..sort((a, b) => a.$1.compareTo(b.$1));

  @override
  Stream<AlarmTap> get taps => _taps.stream;

  @override
  Future<void> set(
    int id,
    DateTime at,
    AlarmContent content,
    AlarmStyle style,
  ) async {
    sets++;
    waiting[id] = (at, content);
  }

  @override
  Future<void> cancel(int id) async {
    cancels++;
    waiting.remove(id);
  }

  @override
  Future<bool> areAllowed() async => allowed;

  @override
  Future<bool> askToAllow() async {
    asked.add('allow');
    return allowed = allowed || answer;
  }

  @override
  Future<bool> areExact() async => exact;

  @override
  Future<void> askForExact() async {
    asked.add('exact');
    exact = true;
  }

  @override
  Future<bool> isBatteryLimited() async => battery;

  @override
  Future<void> openBatterySettings() async => asked.add('battery');

  @override
  Future<void> openReminderSettings() async => asked.add('settings');

  @override
  Future<String?> openedBy() async => launch;

  @override
  Future<void> startDailyJob() async => asked.add('daily');

  @override
  Future<void> setSyncJob({required bool isOn}) async =>
      asked.add(isOn ? 'sync' : 'no sync');

  @override
  Future<void> sendWhenOnline() async => asked.add('send');

  /// When the app will be woken to send the daily update.
  DateTime? updateJob;

  @override
  Future<void> setUpdateJob(DateTime? at) async => updateJob = at;
}
