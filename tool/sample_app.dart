import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../test/support/sample_day.dart';

/// The real app with the prototype's example day, for trying it on a phone:
/// `flutter run -t tool/sample_app.dart`.
///
/// It keeps everything in memory, so it never touches the real database.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(NativeDatabase.memory());
  await addSampleDay(db);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(_SampleDayClock()),
      ],
      child: const DaytwineApp(),
    ),
  );
}

/// The sample date with the phone's real time of day.
class _SampleDayClock implements Clock {
  @override
  DateTime nowUtc() {
    final now = const SystemClock().nowUtc();
    return DateTime.utc(2027, 1, 26, now.hour, now.minute, now.second);
  }
}
