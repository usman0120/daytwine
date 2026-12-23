import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts, so image tests show real letters.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['ReadexPro', 'NotoSansArabic']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  }
  if (!Platform.isWindows) {
    final local = goldenFileComparator as LocalFileComparator;
    goldenFileComparator = _TolerantComparator(local.basedir);
  }
  await testMain();
}

/// The images are made on Windows. Other systems smooth letter edges slightly
/// differently, so a small difference is accepted there and none on Windows.
class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(Uri folder) : super(folder.resolve('any_test.dart'));

  static const _allowed = 0.015;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= _allowed) return true;
    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}
