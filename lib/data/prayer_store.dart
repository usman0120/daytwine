import 'dart:convert';

import 'package:daytwine/core/named_zone.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:drift/drift.dart';

/// Keeps the choices of the prayer part on this phone (P1 to P7).
class PrayerStore {
  const PrayerStore(this._db);

  static const _key = 'prayer';

  final AppDatabase _db;

  Future<PrayerSettings> read() async =>
      _decode(await _row().getSingleOrNull());

  Stream<PrayerSettings> watch() =>
      _row().watchSingleOrNull().map(_decode).distinct();

  /// Changes one thing and keeps the rest.
  Future<void> change(PrayerSettings Function(PrayerSettings now) change) =>
      _db.transaction(() async {
        final next = change(await read());
        await _db
            .into(_db.kv)
            .insertOnConflictUpdate(
              KvCompanion.insert(key: _key, value: jsonEncode(next.toJson())),
            );
        await enqueue(_db, 'private/settings/$_key');
      });

  /// Whether the person keeps any of the five prayers.
  Stream<bool> watchIsOn() =>
      (_db.selectOnly(_db.routines)
            ..addColumns([_db.routines.id])
            ..where(
              _db.routines.prayer.isIn([
                    for (final prayer in Prayer.values) prayer.name,
                  ]) &
                  _db.routines.status.equals('active'),
            )
            ..limit(1))
          .watch()
          .map((rows) => rows.isNotEmpty)
          .distinct();

  SimpleSelectStatement<Kv, KvRow> _row() =>
      _db.select(_db.kv)..where((k) => k.key.equals(_key));

  static PrayerSettings _decode(KvRow? row) {
    if (row == null) return const PrayerSettings();
    try {
      return PrayerSettings.fromJson(
        jsonDecode(row.value) as Map<String, Object?>,
      );
    } on FormatException {
      return const PrayerSettings();
    }
  }
}

/// Null until a city is chosen.
PrayerTimes? prayerTimesOf(PrayerSettings settings) => settings.city == null
    ? null
    : PrayerTimes(settings, NamedZone(settings.city!.zone));

/// The same as the app shows, for work done while it is closed.
Future<PrayerClock> readPrayerClock(
  AppDatabase db, {
  required DateTime now,
  required Day today,
  required ZoneRules zone,
}) async {
  final settings = await PrayerStore(db).read();
  return PrayerClock.at(
    now,
    settings,
    prayerTimesOf(settings),
    today: today,
    zone: zone,
  );
}
