import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> _load(String language) {
  final json = jsonDecode(
    File('l10n/app_$language.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  return {
    for (final e in json.entries)
      if (!e.key.startsWith('@')) e.key: e.value as String,
  };
}

Set<String> _placeholders(String s) =>
    RegExp(r'(?<!\w)\{(\w+)[,}]').allMatches(s).map((m) => m[1]!).toSet();

void main() {
  final english = _load('en');
  final urdu = _load('ur');

  test('Urdu has every English string and no others', () {
    expect(urdu.keys.toSet(), english.keys.toSet());
  });

  test('both languages use the same placeholders', () {
    for (final key in english.keys) {
      expect(
        _placeholders(urdu[key]!),
        _placeholders(english[key]!),
        reason: key,
      );
    }
  });
}
