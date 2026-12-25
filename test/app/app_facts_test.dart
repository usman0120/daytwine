import 'dart:io';

import 'package:daytwine/app/app_facts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final texts = {
    for (final name in ['privacy-policy', 'terms-of-use', 'health-notice'])
      name: File('docs/legal/$name.md').readAsStringSync(),
  };
  // Not the note to the owner, which speaks about brackets.
  Iterable<String> brackets(String text) => RegExp(r'\[[A-Z ]+\]')
      .allMatches(text.split('\n').where((l) => !l.startsWith('>')).join('\n'))
      .map((m) => m[0]!);

  test('the facts fill every gap in the legal texts', () {
    const facts = AppFacts(
      supportEmail: 'help@example.com',
      operator: 'Someone',
      address: 'Street 1',
      country: 'Somewhere',
      legalDate: '1 March 2027',
      reportsKept: '12 months',
    );
    for (final MapEntry(key: name, value: text) in texts.entries) {
      expect(brackets(facts.fill(text)), isEmpty, reason: name);
    }
  });

  test('an unknown fact stays easy to see', () {
    expect(brackets(const AppFacts().fill(texts['terms-of-use']!)), isNotEmpty);
  });
}
