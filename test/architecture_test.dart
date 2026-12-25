import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The layer rules from CLAUDE.md, checked on every build.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map(
        (f) => (path: f.path.replaceAll(r'\', '/'), code: f.readAsStringSync()),
      )
      .toList();

  List<String> offenders(RegExp banned, bool Function(String path) where) => [
    for (final f in files)
      if (where(f.path) && banned.hasMatch(f.code)) f.path,
  ];

  test('there are files to check', () => expect(files, isNotEmpty));

  test('domain is plain Dart', () {
    final banned = RegExp(
      "import 'package:(flutter|material_ui|cupertino_ui|drift|sqlite3|firebase|cloud_firestore)|"
      "import 'dart:ui'|"
      "import 'package:daytwine/(?!domain/|core/)",
    );
    expect(offenders(banned, (p) => p.startsWith('lib/domain/')), isEmpty);
  });

  test('only lib/data imports Firestore', () {
    final banned = RegExp("import 'package:cloud_firestore");
    expect(offenders(banned, (p) => !p.startsWith('lib/data/')), isEmpty);
  });

  test('only lib/platform imports phone packages', () {
    final banned = RegExp(
      "import 'package:(flutter_local_notifications|phone_widget|workmanager|permission_handler)",
    );
    expect(offenders(banned, (p) => !p.startsWith('lib/platform/')), isEmpty);
  });

  test('nothing imports the old Material library', () {
    final banned = RegExp("import 'package:flutter/material.dart'");
    expect(offenders(banned, (p) => !p.startsWith('lib/app/l10n/')), isEmpty);
  });

  test('only the clock reads the current time', () {
    final banned = RegExp(r'DateTime\.(now|timestamp)\(');
    expect(offenders(banned, (p) => p != 'lib/core/clock.dart'), isEmpty);
  });

  test('a release build keeps the icon that only Dart names', () {
    final icon = RegExp(r"AndroidInitializationSettings\('(\w+)'\)")
        .firstMatch(File('lib/platform/phone_alarms.dart').readAsStringSync())!
        .group(1);
    const res = 'android/app/src/main/res';
    expect(File('$res/drawable/$icon.xml').existsSync(), isTrue);
    expect(
      File('$res/raw/keep.xml').readAsStringSync(),
      contains('@drawable/$icon"'),
    );
  });
}
