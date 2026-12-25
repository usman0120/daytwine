import 'dart:convert';
import 'dart:typed_data';

import 'package:daytwine/data/backup.dart';
import 'package:daytwine/data/csv_export.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';

import '../support/open_app.dart';
import '../support/sample_day.dart';
import 'helpers.dart';

const _password = 'a long password';
final _today = Day(2027, 1, 26);

/// Everything a person would count: every day's amounts for every routine.
Future<List<String>> _totals(AppDatabase db) async => [
  for (final routine in await readRoutineDays(db, to: _today, today: _today))
    for (var i = 0; i < 60; i++)
      if (routine.judge.resultOn(_today.addDays(-i)) case final result)
        [
          routine.title,
          _today.addDays(-i),
          result.status.name,
          result.amount,
          result.target,
        ].join(' '),
];

Matcher _fails(BackupProblem problem) => throwsA(
  isA<BackupException>().having((e) => e.problem, 'problem', problem),
);

void main() {
  late AppDatabase db;
  late Backup backup;

  setUp(() async {
    db = openTestDatabase();
    await addSampleDay(db, month: true);
    await SettingsStore(db).change((s) => s.copyWith(accent: 'rose'));
    backup = Backup(db, memory: 64, iterations: 1);
  });

  test('restores on an empty phone with the same totals (H6)', () async {
    final file = await backup.make(_password);
    final other = openTestDatabase();
    await Backup(other, memory: 64, iterations: 1).restore(file, _password);
    final before = await _totals(db);
    expect(before.length, greaterThan(100));
    expect(await _totals(other), before);
    expect((await SettingsStore(other).read()).accent, 'rose');
  });

  test('uses the real strength of the lock', () async {
    final real = Backup(db);
    expect((real.memory, real.iterations, real.inPlace), (19456, 2, false));
    final file = await real.make(_password);
    await real.restore(file, _password);
    await expectLater(
      backup.restore(file, _password),
      _fails(BackupProblem.wrongPassword),
    );
  });

  test('takes the place of what was there', () async {
    final before = await _totals(db);
    final file = await backup.make(_password);
    await db.customStatement(
      "UPDATE routines SET title = 'Changed' WHERE id = 'water'",
    );
    await backup.restore(file, _password);
    expect(await _totals(db), before);
  });

  test('no word can be read in the file', () async {
    final file = await backup.make(_password);
    final text = latin1.decode(file);
    for (final word in ['Water', 'Fajr', 'routines', _password]) {
      expect(text, isNot(contains(word)));
    }
  });

  test('two files of the same day are different', () async {
    expect(await backup.make(_password), isNot(await backup.make(_password)));
  });

  group('changes nothing when', () {
    late Uint8List file;
    late List<String> before;

    setUp(() async {
      file = await backup.make(_password);
      await db.customStatement(
        "UPDATE routines SET title = 'Newer' WHERE id = 'water'",
      );
      before = await _totals(db);
    });

    Future<void> refuses(Uint8List file, String password, BackupProblem why) =>
        expectLater(
          backup.restore(file, password),
          _fails(why),
        ).then((_) async => expect(await _totals(db), before));

    test('the password is wrong', () async {
      await refuses(file, 'another password', BackupProblem.wrongPassword);
    });

    test('one byte was changed', () async {
      file[file.length ~/ 2] ^= 1;
      await refuses(file, _password, BackupProblem.wrongPassword);
      file[file.length ~/ 2] ^= 1;
      // The version belongs to what is locked, too.
      file[8] = 0;
      await refuses(file, _password, BackupProblem.wrongPassword);
    });

    test('the file is cut short, empty or something else', () async {
      for (final other in [
        Uint8List(0),
        file.sublist(0, 20),
        Uint8List.fromList(utf8.encode('a letter to a friend, ' * 9)),
      ]) {
        await refuses(other, _password, BackupProblem.notABackup);
      }
    });

    test('the file comes from a newer app', () async {
      file[8] = 2;
      await refuses(file, _password, BackupProblem.tooNew);
    });
  });

  test('clearing leaves only what Android must still take back', () async {
    await db
        .into(db.kv)
        .insert(KvCompanion.insert(key: 'alarm_texts', value: '{}'));
    await backup.clear();
    for (final table in db.allTables) {
      if (table.actualTableName == 'kv') continue;
      expect(
        await db.customSelect('SELECT * FROM ${table.actualTableName}').get(),
        isEmpty,
        reason: table.actualTableName,
      );
    }
    expect((await db.select(db.kv).get()).map((r) => r.key), ['alarm_texts']);
  });

  group('table export (H6)', () {
    Future<List<String>> lines() async {
      final file = await exportCsv(
        db,
        today: _today,
        zone: Riyadh(),
        words: (
          heads: 'Date Routine Result Amount Target Unit Time Note'.split(' '),
          status: (s) => s.name,
          unit: (u) => u,
          later: 'later',
        ),
      );
      expect(file.take(3), [0xEF, 0xBB, 0xBF], reason: 'Excel needs it');
      return utf8.decode(file.sublist(3)).trim().split('\r\n');
    }

    test('has one line for each routine and day, oldest first', () async {
      final all = await lines();
      expect(all.first, 'Date,Routine,Result,Amount,Target,Unit,Time,Note');
      expect(all, contains('2027-01-26,Fajr,done,1,1,,05:21,'));
      expect(
        all.where((l) => l.startsWith('2027-01-26,Water,')).single,
        '2027-01-26,Water,open,6,10,glasses,14:40,',
      );
      final days = [for (final l in all.skip(1)) l.substring(0, 10)];
      expect(days, [...days]..sort());
      expect(days.last, '2027-01-26');
    });

    test('an archived routine keeps its past', () async {
      final before = (await lines()).where((l) => l.contains('Water')).length;
      await db.customStatement(
        "UPDATE routines SET status = 'archived' WHERE id = 'water'",
      );
      final after = (await lines()).where((l) => l.contains('Water')).length;
      expect(after, before);
    });

    test('a name can hold commas, quotes and formulas', () {
      expect(csvCell('Tea, "green"'), '"Tea, ""green"""');
      expect(csvCell('=1+1'), "'=1+1");
      expect(csvCell('two\nlines'), '"two\nlines"');
      expect(csvCell('پانی'), 'پانی');
    });
  });
}
