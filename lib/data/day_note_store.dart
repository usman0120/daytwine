import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_reasons.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

/// What the person wrote about a day (U1). Private until it is put on an
/// update.
@immutable
class DayNote {
  const DayNote({
    this.mood,
    this.note = '',
    this.reasons = const {},
    this.isClosed = false,
  });

  static const maxLength = 140;

  /// From 1 to 5.
  final int? mood;
  final String note;

  /// By routine and place in the day.
  final Map<(String, int), Reason> reasons;

  /// The person has finished this day.
  final bool isClosed;
}

class DayNoteStore {
  const DayNoteStore(this._db, {required this._clock});

  final AppDatabase _db;
  final Clock _clock;

  Future<DayNote> read(Day day) async => _decode(
    await (_db.select(
      _db.dayNotes,
    )..where((n) => n.day.equals('$day'))).getSingleOrNull(),
  );

  Stream<DayNote> watch(Day day) => (_db.select(
    _db.dayNotes,
  )..where((n) => n.day.equals('$day'))).watchSingleOrNull().map(_decode);

  static DayNote _decode(DayNoteRow? row) => row == null
      ? const DayNote()
      : DayNote(
          mood: row.mood,
          note: row.note ?? '',
          isClosed: row.closedAt != null,
          reasons: {
            for (final MapEntry(:key, :value)
                in (jsonDecode(row.reasons) as Map<String, Object?>).entries)
              if (key.lastIndexOf('/') case final cut when cut > 0)
                (key.substring(0, cut), int.parse(key.substring(cut + 1))):
                    Reason.fromJson(value! as Map<String, Object?>),
          },
        );

  /// Finishes [day]. Every part may be empty. A reason of null is removed,
  /// and what is not named stays.
  Future<void> finish(
    Day day, {
    required int? mood,
    required String note,
    Map<DaySlot, Reason?> reasons = const {},
  }) => _db.transaction(() async {
    final words = note.trim();
    if (words.length > DayNote.maxLength) {
      throw ArgumentError('The note is too long');
    }
    final row = DayNotesCompanion(
      day: Value('$day'),
      mood: Value(mood),
      note: Value(words.isEmpty ? null : words),
      closedAt: Value(_clock.nowUtc().millisecondsSinceEpoch ~/ 1000),
    );
    await _db.into(_db.dayNotes).insert(row, onConflict: DoUpdate((_) => row));
    for (final MapEntry(key: slot, value: reason) in reasons.entries) {
      await writeReason(_db, slot.routineId, slot.day, slot.slot, reason);
    }
    await _db
        .into(_db.outbox)
        .insert(
          OutboxCompanion.insert(path: 'private/notes/$day', payload: '{}'),
        );
  });
}
