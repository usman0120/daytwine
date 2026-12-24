import 'dart:io';

import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'helpers.dart';

/// Every table, column, link and index, in a form that can be compared.
Map<String, Object> shapeOf(
  List<Map<String, Object?>> Function(String) select,
) {
  final names = [
    for (final row in select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    ))
      row['name']! as String,
  ];
  // The words of a CREATE TABLE, without comments, spaces, quotes and capitals.
  String plain(Object? sql) =>
      '$sql'.toLowerCase().replaceAll(RegExp(r'--.*|[\s"]'), '');
  return {
    for (final name in names)
      name: [
        select('PRAGMA table_info($name)'),
        select('PRAGMA foreign_key_list($name)'),
        plain(
          select("SELECT sql FROM sqlite_master WHERE name = '$name'")
              .single['sql'],
        ),
      ],
    'indexes': [
      for (final row in select(
        "SELECT sql FROM sqlite_master WHERE type = 'index' "
        'AND sql IS NOT NULL ORDER BY name',
      ))
        plain(row['sql']),
    ],
  };
}

List<Map<String, Object?>> Function(String) selectFrom(Database db) =>
    (sql) => [for (final row in db.select(sql)) Map.of(row)];

void main() {
  test('the app has exactly the tables of database/schema.sql', () async {
    final spec = sqlite3.openInMemory()
      ..execute(File('database/schema.sql').readAsStringSync());
    addTearDown(spec.close);
    final raw = sqlite3.openInMemory();
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final expected = shapeOf(selectFrom(spec));
    expect(expected, hasLength(21));
    expect(shapeOf(selectFrom(raw)), expected);
  });

  test('links between tables are enforced', () async {
    final db = openTestDatabase();
    final on = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(on.read<int>('foreign_keys'), 1);
    await expectLater(
      db.customStatement(
        'INSERT INTO routines (id, space_id, title, icon, kind, status, '
        "created_at, updated_at) VALUES ('r', 'nowhere', 't', 'i', 'tick', "
        "'active', 0, 0)",
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('nothing can be saved without an ID', () async {
    final db = openTestDatabase();
    await expectLater(
      db.customStatement('INSERT INTO blocked (uid, at) VALUES (NULL, 0)'),
      throwsA(isA<SqliteException>()),
    );
  });
}
