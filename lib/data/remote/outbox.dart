import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';

/// Marks something to be sent. Call it in the transaction that changes it.
Future<void> enqueue(
  AppDatabase db,
  String path, [
  Map<String, Object?> payload = const {},
]) => db
    .into(db.outbox)
    .insert(OutboxCompanion.insert(path: path, payload: jsonEncode(payload)));

/// Whether something at [path] waits to be sent. Then this phone knows better
/// than the cloud.
Future<bool> isWaiting(AppDatabase db, String path) async =>
    await (db.select(db.outbox)
          ..where((o) => o.path.equals(path))
          ..limit(1))
        .getSingleOrNull() !=
    null;

/// Marks everything on this phone to be sent, such as at the first sign-in.
/// It takes the place of what was waiting. Without [settings] the account's
/// own ones are kept.
Future<void> enqueueAll(
  AppDatabase db, {
  bool settings = true,
}) => db.transaction(() async {
  await db.delete(db.outbox).go();
  Future<void> all(String select) =>
      db.customStatement('INSERT INTO outbox (path, payload) $select');
  // The plan of someone else is theirs to keep.
  const mine = "space_id IN (SELECT id FROM spaces WHERE my_role <> 'helper')";
  // Routines first, because the days name them.
  await all(
    "SELECT 'spaces/' || space_id || '/routines/' || id, '{}' FROM routines "
    'WHERE $mine ORDER BY created_at, id',
  );
  await all(
    "SELECT 'spaces/' || space_id || '/pauses/' || id, '{}' FROM pauses WHERE $mine",
  );
  await all("SELECT 'private/goals/' || id, '{}' FROM goals");
  await all(
    "SELECT DISTINCT 'private/reminders/' || routine_id, '{}' FROM reminders",
  );
  if (settings) await enqueueSettings(db);
  await all(
    "SELECT DISTINCT 'spaces/' || space_id || '/days/' || day, "
    """'{"all":true}' FROM events WHERE $mine""",
  );
  await all("SELECT 'private/notes/' || day, '{}' FROM day_notes");
  db.markTablesUpdated([db.outbox]);
});

/// What there is only one of in an account.
Future<void> enqueueSettings(AppDatabase db) => db.transaction(() async {
  await db.customStatement(
    "INSERT INTO outbox (path, payload) SELECT 'private/makeup', '{}' "
    'FROM makeup_opening LIMIT 1',
  );
  await db.customStatement(
    'INSERT INTO outbox (path, payload) '
    "SELECT 'private/settings/' || key, '{}' FROM kv "
    "WHERE key IN ('settings', 'prayer')",
  );
  db.markTablesUpdated([db.outbox]);
});
