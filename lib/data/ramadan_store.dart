import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:drift/drift.dart';

/// Begins and ends the month that the person confirmed (P5).
class RamadanStore {
  const RamadanStore(this._db, this._routines);

  static const _pack = 'ramadan/';

  final AppDatabase _db;
  final RoutineStore _routines;

  /// Adds [chosen] for 30 days from [start]. Nothing begins by itself.
  Future<void> begin(
    Day start,
    Iterable<PackRoutine> chosen, {
    required Day today,
  }) => _db.transaction(() async {
    // From another year, or from a wrong first date.
    await stop(today: today);
    // A fast that was already kept can still be filled in.
    for (final routine in chosen) {
      final draft = routine.draft(start);
      await _routines.add(
        draft.copyWith(until: () => start.addDays(_days - 1)),
        pack: routine.key,
        faith: routine.faith,
      );
    }
    await PrayerStore(_db).change(
      (now) => now.copyWith(ramadanStart: () => start, ramadanDays: _days),
    );
  });

  static const _days = 30;

  /// The moon decides between 29 and 30 days.
  Future<void> setDays(int days, {required Day today}) =>
      _db.transaction(() async {
        final store = PrayerStore(_db);
        final start = (await store.read()).ramadanStart;
        if (start == null) return;
        final last = start.addDays(days - 1);
        for (final id in await _active()) {
          final saved = await _routines.read(id, today: today);
          // Changed on the last evening, the next day must stay closed.
          if (saved.draft.until == last) continue;
          await _routines.save(
            id,
            saved.draft.copyWith(until: () => last),
            today: last < today ? last : today,
          );
        }
        await store.change((now) => now.copyWith(ramadanDays: days));
      });

  /// It has not begun after all.
  Future<void> stop({required Day today}) => _db.transaction(() async {
    for (final id in await _active()) {
      await _routines.archive(id, today: today);
    }
    await PrayerStore(_db)
        .change((now) => now.copyWith(ramadanStart: () => null));
  });

  Future<List<String>> _active() async => [
    for (final row in await (_db.select(
      _db.routines,
    )..where((r) => r.pack.like('$_pack%') & r.status.equals('active'))).get())
      row.id,
  ];
}
