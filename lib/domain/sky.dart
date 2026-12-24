enum SkyPhase { dawn, day, dusk, night }

/// The sky above a day, between the sunrise and sunset of the person's city,
/// or on a fixed clock until one is chosen (J5).
class Sky {
  const Sky._(this.phase, this.along);

  /// [minutes], [sunrise] and [sunset] are the local time in minutes after
  /// midnight.
  factory Sky.at(int minutes, {int sunrise = _sunrise, int sunset = _sunset}) {
    final daylight = sunset - sunrise;
    // Dawn and dusk stay apart on a short winter day.
    final edge = daylight < 6 * 60 ? daylight ~/ 3 : 2 * 60;
    // In the far north the sun may set after midnight.
    final since = (minutes - sunrise) % (24 * 60);
    final phase = switch (since) {
      _ when since < edge => SkyPhase.dawn,
      _ when since < daylight - edge => SkyPhase.day,
      _ when since < daylight => SkyPhase.dusk,
      _ => SkyPhase.night,
    };
    final (start, length) = phase == SkyPhase.night
        ? (sunset, 24 * 60 - daylight)
        : (sunrise, daylight);
    final passed = (minutes - start) % (24 * 60) / length;
    return Sky._(phase, _edge + passed * (1 - 2 * _edge));
  }

  static const int _sunrise = 5 * 60;
  static const int _sunset = 19 * 60;
  static const _edge = 0.12;

  final SkyPhase phase;

  /// How far the sun or moon is along its path, from 0 to 1.
  final double along;
}
