import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts, so image tests show real letters.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['ReadexPro', 'NotoSansArabic']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    final font = FontLoader(family)
      ..addFont(Future.syncValue(ByteData.sublistView(bytes)));
    await font.load();
  }
  await testMain();
}
