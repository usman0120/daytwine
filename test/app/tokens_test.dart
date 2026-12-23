import 'dart:convert';
import 'dart:io';

import 'package:daytwine/app/theme/tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Color _hex(Object? value) =>
    Color(0xFF000000 | int.parse((value! as String).substring(1), radix: 16));

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  final json = jsonDecode(
    File('design/tokens.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  Map<String, dynamic> group(String key) => json[key] as Map<String, dynamic>;

  for (final brightness in Brightness.values) {
    test('${brightness.name} palette equals tokens.json', () {
      final p = Palette.of(brightness, Accent.petrol);
      final actual = {
        'background': p.background,
        'surface': p.surface,
        'text': p.text,
        'quiet': p.quiet,
        'empty': p.empty,
        'edge': p.edge,
        'primary': p.primary,
        'onPrimary': p.onPrimary,
        'thread': p.thread,
        'tint': p.tint,
        'danger': p.danger,
      };
      expect(
        actual,
        group(brightness.name).map((k, v) => MapEntry(k, _hex(v))),
      );
    });

    for (final accent in Accent.values) {
      test('${brightness.name} ${accent.name} text is readable', () {
        final p = Palette.of(brightness, accent);
        for (final under in [p.background, p.surface]) {
          expect(_contrast(p.text, under), greaterThanOrEqualTo(4.5));
          expect(_contrast(p.quiet, under), greaterThanOrEqualTo(4.5));
          expect(_contrast(p.primary, under), greaterThanOrEqualTo(4.5));
        }
        expect(_contrast(p.onPrimary, p.primary), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.edge, p.background), greaterThanOrEqualTo(3));
      });
    }
  }

  test('accents equal tokens.json', () {
    final accents = group('accents');
    expect(accents, hasLength(Accent.values.length));
    for (final a in Accent.values) {
      final name = a.name[0].toUpperCase() + a.name.substring(1);
      expect([a.light, a.dark], (accents[name] as List).map(_hex));
    }
  });

  test('routine colours equal tokens.json', () {
    final fills = group('routineColours');
    expect(fills, hasLength(RoutineColour.values.length));
    for (final c in RoutineColour.values) {
      final fill = _hex(fills[c.name]);
      expect(c.fill, fill);
      expect(
        c.ring(Brightness.light),
        _hex(group('openRingLight')[c.name] ?? fills[c.name]),
      );
      expect(c.ring(Brightness.dark), _hex(group('openRingDark')[c.name]));
      expect(c.onFill, _hex(group('onRoutineColour')[c.name] ?? '#FFFFFF'));
    }
  });

  test('motion equals tokens.json', () {
    expect(group('motionMs'), {
      'circle': Motion.circle.inMilliseconds,
      'stamp': Motion.stamp.inMilliseconds,
      'sky': Motion.sky.inMilliseconds,
      'sheet': Motion.sheet.inMilliseconds,
    });
  });
}
