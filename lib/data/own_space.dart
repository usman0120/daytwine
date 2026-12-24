import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/drift.dart';

/// The space of a person who has no account yet.
const personalSpace = 'personal';

/// The person's own space, made on first use.
Future<String> ownSpace(AppDatabase db) async {
  final own =
      await (db.select(db.spaces)
            ..where((s) => s.type.equals('personal') & s.endedAt.isNull())
            ..limit(1))
          .getSingleOrNull();
  if (own != null) return own.id;
  await db
      .into(db.spaces)
      .insert(
        SpacesCompanion.insert(
          id: personalSpace,
          type: 'personal',
          myRole: 'doer',
          title: '',
        ),
      );
  return personalSpace;
}
