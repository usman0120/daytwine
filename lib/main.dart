import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  // The first picture already has the right theme, language and page.
  await readStart(container);
  runApp(
    UncontrolledProviderScope(container: container, child: const DaytwineApp()),
  );
}
