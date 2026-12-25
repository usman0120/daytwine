import 'package:daytwine/data/database/app_database.steps.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

part 'app_database.g.dart';

/// A reminder's Done button and the daily job open the same file while the app
/// may be open, so they wait for each other.
void _shareWithBackground(CommonDatabase db) => db
  ..execute('PRAGMA journal_mode = WAL')
  ..execute('PRAGMA busy_timeout = 5000');

/// Everything the app knows. Screens read only from here.
///
/// To change a table: edit `tables.drift` and `database/schema.sql`, raise
/// [schemaVersion], run `dart run build_runner build` and
/// `dart run drift_dev make-migrations`, then add the step below and a test.
@DriftDatabase(include: {'tables.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The database file on this phone.
  AppDatabase.onPhone()
    : super(
        driftDatabase(
          name: 'daytwine',
          native: const DriftNativeOptions(setup: _shareWithBackground),
        ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => transaction(
      () => stepByStep(
        from1To2: (m, schema) async {
          await m.addColumn(schema.routines, schema.routines.colour);
          await m.addColumn(schema.routines, schema.routines.timeZone);
          await m.addColumn(schema.pauses, schema.pauses.routineId);
          await m.addColumn(schema.pauses, schema.pauses.onlyPrayers);
          await m.addColumn(schema.reminders, schema.reminders.important);
        },
        from2To3: (m, schema) =>
            m.addColumn(schema.reminders, schema.reminders.everyMin),
        from3To4: (m, schema) async {
          await m.createTable(schema.invites);
          for (final column in [
            schema.spaces.paused,
            schema.spaces.tellUpdates,
            schema.spaces.summaryAt,
          ]) {
            await m.addColumn(schema.spaces, column);
          }
          await m.addColumn(schema.spaceMembers, schema.spaceMembers.since);
          for (final column in [
            schema.routines.changedBy,
            schema.routines.why,
            schema.routines.sharedFrom,
          ]) {
            await m.addColumn(schema.routines, column);
          }
        },
      )(m, from, to),
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
