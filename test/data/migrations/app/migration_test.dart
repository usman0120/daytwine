import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

/// One row for every table of version 1, parents first.
const _version1 = <String, Map<String, Object?>>{
  'profiles': {
    'id': 'p',
    'kind': 'self',
    'display_name': 'سارہ',
    'time_zone': 'Asia/Karachi',
    'created_at': 1,
  },
  'spaces': {
    'id': 's',
    'type': 'personal',
    'doer_profile_id': 'p',
    'my_role': 'doer',
    'title': 'Mine',
  },
  'space_members': {'space_id': 's', 'uid': 'u', 'role': 'doer', 'name': 'S'},
  'routines': {
    'id': 'r',
    'space_id': 's',
    'title': 'Water',
    'icon': 'drop',
    'kind': 'count',
    'unit': 'glasses',
    'status': 'active',
    'created_at': 1799128800,
    'updated_at': 1799128801,
  },
  'routine_versions': {
    'routine_id': 'r',
    'from_day': '2027-01-01',
    'repeat': 'daily',
    'target': 8.5,
    'slots': '["any"]',
  },
  'events': {
    'id': 'e',
    'space_id': 's',
    'routine_id': 'r',
    'day': '2027-01-02',
    'action': 'done',
    'amount': 2.5,
    'done_at': 1799128800,
    'logged_at': 1799128802,
    'zone': 'Asia/Karachi',
    'source': 'app',
  },
  'pauses': {
    'id': 'x',
    'space_id': 's',
    'from_day': '2027-01-03',
    'reason': 'travel',
  },
  'goals': {
    'id': 'g',
    'routine_id': 'r',
    'amount': 20.0,
    'from_day': '2027-01-01',
    'to_day': '2027-01-31',
  },
  'makeup_opening': {'prayer': 'fajr', 'count': 12, 'as_of': '2027-01-01'},
  'day_results': {
    'routine_id': 'r',
    'day': '2027-01-02',
    'status': 'partlyDone',
    'amount': 2.5,
    'target': 8.5,
  },
  'reminders': {'routine_id': 'r', 'slot': 0, 'offset_min': 15},
  'alarms': {
    'notification_id': 7,
    'routine_id': 'r',
    'day': '2027-01-02',
    'slot': 0,
    'fire_at': 1799128800,
  },
  'daily_updates': {
    'space_id': 's',
    'day': '2027-01-02',
    'state': 'sent',
    'mood': 4,
    'note': 'Good day',
    'done': 5,
    'total': 6,
    'items': '[]',
    'updated_at': 1,
  },
  'update_replies': {
    'space_id': 's',
    'day': '2027-01-02',
    'uid': 'u',
    'emoji': '🌟',
    'text': 'Well done',
  },
  'day_notes': {'day': '2027-01-02', 'mood': 4, 'note': 'Private'},
  'milestones': {'key': 'days50', 'reached_on': '2027-01-02'},
  'inbox': {'id': 'i', 'kind': 'reply', 'at': 1},
  'blocked': {'uid': 'b', 'at': 1},
  'outbox': {'path': 'spaces/s/days/2027-01-02', 'payload': '{}'},
  'kv': {'key': 'language', 'value': 'ur'},
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  test('version 1 becomes version 3 and keeps every row', () async {
    final schema = await verifier.schemaAt(1);
    final raw = schema.rawDatabase;
    for (final MapEntry(key: table, value: row) in _version1.entries) {
      final columns = row.keys.map((name) => '"$name"').join(', ');
      final marks = List.filled(row.length, '?').join(', ');
      raw.execute(
        'INSERT INTO $table ($columns) VALUES ($marks)',
        row.values.toList(),
      );
    }
    Map<String, Object?> rowOf(String table) =>
        Map.of(raw.select('SELECT * FROM $table').single);

    final tables = [
      for (final row in raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%'",
      ))
        row['name'] as String,
    ];
    expect(_version1.keys, unorderedEquals(tables));
    final before = {for (final table in tables) table: rowOf(table)};

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    // Also compares every table with the real version 3.
    await verifier.migrateAndValidate(db, 3);

    const added = {
      'routines': {'colour': 'indigo', 'time_zone': null},
      'pauses': {'routine_id': null, 'only_prayers': 0},
      'reminders': {'important': 0, 'every_min': null},
    };
    for (final table in tables) {
      expect(rowOf(table), {...?before[table], ...?added[table]});
    }
  });

  test('version 2 becomes version 3', () async {
    final db = AppDatabase(await verifier.startAt(2));
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
  });

  test('version 3 becomes version 4', () async {
    final db = AppDatabase(await verifier.startAt(3));
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 4);
  });
}
