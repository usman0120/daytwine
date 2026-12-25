import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final updateWorkProvider = Provider<UpdateWork>(UpdateWork.new);

/// Sends the daily update by itself when the person chose that (U4), and asks
/// Android to do the same when the app is closed.
class UpdateWork {
  UpdateWork(this._ref);

  final Ref _ref;
  DateTime? _planned;

  /// Running it twice sends nothing twice. Returns whether something is on
  /// its way.
  Future<bool> run() async {
    final store = _ref.read(updateStoreProvider);
    final alarms = _ref.read(alarmsProvider);
    final choices = await store.choices();
    if (!choices.isAuto || choices.to.isEmpty) {
      if (_planned != null) await alarms.setUpdateJob(_planned = null);
      return false;
    }
    final db = _ref.read(databaseProvider);
    final zone = _ref.read(phoneZoneProvider);
    final now = _ref.read(clockProvider).nowUtc();
    final settings = await _ref.read(settingsStoreProvider).read();
    final today = dayAt(now, zone, dayEndsAt: settings.dayEndsAt);
    final minute = minutesInto(today, now, zone);
    final sent = await store.sendIfDue(
      today: today,
      minute: minute,
      bedtime: settings.bedtime,
      prayers: await readPrayerClock(db, now: now, today: today, zone: zone),
    );
    final at = choices.sendsAt(settings.bedtime);
    final next = momentOf(minute < at ? today : today.addDays(1), at, zone);
    if (next != _planned) await alarms.setUpdateJob(_planned = next);
    return sent;
  }
}
