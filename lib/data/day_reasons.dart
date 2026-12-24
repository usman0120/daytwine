import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:drift/drift.dart';

// Reasons live beside the day's private note, never in an event, because
// events of shared routines are sent to other people.

String _key(String routineId, int slot) => '$routineId/$slot';

Map<String, Object?> _decode(String? reasons) =>
    reasons == null ? {} : jsonDecode(reasons) as Map<String, Object?>;

Future<DayNoteRow?> _note(AppDatabase db, Day day) => (db.select(
  db.dayNotes,
)..where((n) => n.day.equals('$day'))).getSingleOrNull();

Future<void> _write(
  AppDatabase db,
  Day day,
  Map<String, Object?> reasons,
) async {
  await db
      .into(db.dayNotes)
      .insert(
        DayNotesCompanion.insert(
          day: '$day',
          reasons: Value(jsonEncode(reasons)),
        ),
        onConflict: DoUpdate(
          (_) => DayNotesCompanion(reasons: Value(jsonEncode(reasons))),
        ),
      );
  await enqueue(db, 'private/notes/$day');
}

Future<Reason?> readReason(
  AppDatabase db,
  String routineId,
  Day day,
  int slot,
) async {
  final note = await _note(db, day);
  return switch (_decode(note?.reasons)[_key(routineId, slot)]) {
    final Map<String, Object?> json => Reason.fromJson(json),
    _ => null,
  };
}

/// Saves [reason], or removes it when there is none. Call it in a transaction.
Future<void> writeReason(
  AppDatabase db,
  String routineId,
  Day day,
  int slot,
  Reason? reason,
) async {
  final note = await _note(db, day);
  final reasons = _decode(note?.reasons);
  final key = _key(routineId, slot);
  if (reason != null && !reason.isEmpty) {
    reasons[key] = reason.toJson();
  } else if (reasons.remove(key) == null) {
    return;
  }
  await _write(db, day, reasons);
}

/// Follows a routine whose times changed. A place of null has no time left.
Future<void> moveReasons(
  AppDatabase db,
  String routineId,
  Day day,
  Map<int, int> places,
) async {
  final note = await _note(db, day);
  if (note == null) return;
  final before = _decode(note.reasons);
  final after = <String, Object?>{
    for (final MapEntry(:key, :value) in before.entries)
      if (!key.startsWith('$routineId/'))
        key: value
      else if (places[int.parse(key.split('/').last)] case final place?)
        _key(routineId, place): value,
  };
  await _write(db, day, after);
}
