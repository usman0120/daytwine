import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/appearance.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/sample_day.dart';

/// The real app with the prototype's example day, for trying it on a phone:
/// `flutter run -t tool/sample_app.dart`.
///
/// Add `--dart-define=light=true` for the light theme on a dark phone.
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
        if (const bool.fromEnvironment('light'))
          appearanceProvider.overrideWith(_LightAppearance.new),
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

class _LightAppearance extends AppearanceNotifier {
  @override
  Appearance build() => const Appearance(mode: ThemeMode.light);
}
