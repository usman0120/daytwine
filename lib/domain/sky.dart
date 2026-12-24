enum SkyPhase { dawn, day, dusk, night }

/// The sky above a day, on a fixed clock until a city is chosen (J5).
class Sky {
  const Sky._(this.phase, this.along);

  /// [minutes] is the local time in minutes after midnight.
  factory Sky.at(int minutes) {
    final phase = switch (minutes ~/ 60) {
      < _sunrise => SkyPhase.night,
      < _sunrise + 2 => SkyPhase.dawn,
      < _sunset - 2 => SkyPhase.day,
      < _sunset => SkyPhase.dusk,
      _ => SkyPhase.night,
    };
    final (start, length) = phase == SkyPhase.night
        ? (_sunset * 60, 24 * 60 - (_sunset - _sunrise) * 60)
        : (_sunrise * 60, (_sunset - _sunrise) * 60);
    final passed = (minutes - start) % (24 * 60) / length;
    return Sky._(phase, _edge + passed * (1 - 2 * _edge));
  }

  static const _sunrise = 5;
  static const _sunset = 19;
  static const _edge = 0.12;

  final SkyPhase phase;

  /// How far the sun or moon is along its path, from 0 to 1.
  final double along;
}
