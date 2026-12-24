import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:daytwine/domain/city.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/hijri.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:meta/meta.dart';

enum Prayer {
  fajr(5 * 60 + 15),
  dhuhr(12 * 60 + 15),
  asr(15 * 60 + 45),
  maghrib(18 * 60),
  isha(19 * 60 + 30);

  Prayer(this.usual);

  /// A usual time in minutes after midnight, while no city is known.
  final int usual;
}

/// What else belongs to the prayer part, as it is saved with a routine. It is
/// private in the same way as the five prayers.
abstract final class FaithItem {
  static const fast = 'fast';
  static const taraweeh = 'taraweeh';
  static const quran = 'quran';
}

enum PrayerMethod { ummAlQura, karachi, muslimWorldLeague, egypt, isna }

enum AsrRule { standard, hanafi }

/// How the far north and south get their Fajr and Isha.
enum HighLatitudeRule { middleOfNight, seventhOfNight, twilightAngle }

/// How the person's prayer times are worked out, and what the prayer part
/// shows (P1, P2, P4, P5, P6). Nobody else ever gets them.
@immutable
class PrayerSettings {
  const PrayerSettings({
    this.city,
    this.method = PrayerMethod.muslimWorldLeague,
    this.asr = AsrRule.standard,
    this.highLatitude,
    this.minutes = const {},
    this.hijriShift = 0,
    this.showHijri = true,
    this.jumuah = true,
    this.askCongregation = true,
    this.ramadanMode = true,
    this.ramadanStart,
    this.ramadanDays = 30,
    this.makeupPace = 1,
  });

  /// What most people in the city's country follow. Anyone can change it.
  factory PrayerSettings.usualFor(City city) {
    final (method, asr) = switch (city.country) {
      'PK' || 'IN' || 'BD' || 'AF' => (PrayerMethod.karachi, AsrRule.hanafi),
      'SA' => (PrayerMethod.ummAlQura, AsrRule.standard),
      'EG' => (PrayerMethod.egypt, AsrRule.standard),
      'US' || 'CA' => (PrayerMethod.isna, AsrRule.standard),
      _ => (PrayerMethod.muslimWorldLeague, AsrRule.standard),
    };
    return PrayerSettings(city: city, method: method, asr: asr);
  }

  /// What is missing or damaged gets its usual value.
  factory PrayerSettings.fromJson(Map<String, Object?> json) {
    const usual = PrayerSettings();
    T read<T extends Object>(String key, T fallback) => switch (json[key]) {
      final T value => value,
      _ => fallback,
    };
    final minutes = read<Map<String, Object?>>('minutes', const {});
    return PrayerSettings(
      city: switch (json['city']) {
        final Map<String, Object?> city => City.fromJson(city),
        _ => null,
      },
      method: PrayerMethod.values.asNameMap()[json['method']] ?? usual.method,
      asr: AsrRule.values.asNameMap()[json['asr']] ?? usual.asr,
      highLatitude: HighLatitudeRule.values.asNameMap()[json['highLatitude']],
      minutes: {
        for (final prayer in Prayer.values)
          if (minutes[prayer.name] case final int by when by != 0)
            prayer: by.clamp(-maxMinutes, maxMinutes),
      },
      hijriShift: read(
        'hijriShift',
        usual.hijriShift,
      ).clamp(-maxShift, maxShift),
      showHijri: read('showHijri', usual.showHijri),
      jumuah: read('jumuah', usual.jumuah),
      askCongregation: read('askCongregation', usual.askCongregation),
      ramadanMode: read('ramadanMode', usual.ramadanMode),
      ramadanStart: switch (json['ramadanStart']) {
        final String day => Day.parse(day),
        _ => null,
      },
      ramadanDays: read('ramadanDays', usual.ramadanDays) == 29 ? 29 : 30,
      makeupPace: read('makeupPace', usual.makeupPace).clamp(1, maxPace),
    );
  }

  static const maxMinutes = 5;
  static const maxShift = 2;
  static const maxPace = 20;

  /// Above this latitude Fajr and Isha need a rule in summer.
  static const highLatitudeFrom = 48;

  final City? city;
  final PrayerMethod method;
  final AsrRule asr;

  /// Null is the recommended one.
  final HighLatitudeRule? highLatitude;

  /// Minutes added to a time, from -5 to +5.
  final Map<Prayer, int> minutes;

  /// Days added to the Hijri date, from -2 to +2.
  final int hijriShift;
  final bool showHijri;

  /// Friday prayer takes the place of Dhuhr.
  final bool jumuah;
  final bool askCongregation;

  /// Asks whether Ramadan began when it is near.
  final bool ramadanMode;

  /// The first fast. Null until the person confirmed it (P5).
  final Day? ramadanStart;

  /// 29 or 30, as the moon decides.
  final int ramadanDays;

  /// How many missed prayers the person makes up a day.
  final int makeupPace;

  bool get isFarNorthOrSouth =>
      city != null && city!.latitude.abs() > highLatitudeFrom;

  HighLatitudeRule get usedHighLatitude =>
      highLatitude ??
      (isFarNorthOrSouth
          ? HighLatitudeRule.seventhOfNight
          : HighLatitudeRule.middleOfNight);

  HijriDate? hijriOf(Day day) => HijriDate.of(day, shift: hijriShift);

  /// Whether the person confirmed that [day] is a day of Ramadan.
  bool isRamadan(Day day) {
    final start = ramadanStart;
    return start != null && day >= start && day < start.addDays(ramadanDays);
  }

  /// The confirmed Ramadan that has not ended by [today].
  Day? currentRamadan(Day today) {
    final start = ramadanStart;
    return start != null && today < start.addDays(ramadanDays) ? start : null;
  }

  /// Whether to ask now if Ramadan began (P5).
  bool asksForRamadan(Day today) {
    final expected = expectedRamadan(today);
    if (!ramadanMode || expected == null || currentRamadan(today) != null) {
      return false;
    }
    // A sighting is known on the evening before.
    final away = expected.daysSince(today);
    return away <= 2 && away >= -10;
  }

  /// When the next Ramadan should begin, by the corrected calendar. During
  /// Ramadan it is the one that runs.
  Day? expectedRamadan(Day today) {
    final now = hijriOf(today);
    if (now == null) return null;
    final year = now.month > HijriDate.ramadan ? now.year + 1 : now.year;
    return HijriDate(year, HijriDate.ramadan, 1).toDay(shift: hijriShift);
  }

  Map<String, Object?> toJson() => {
    'city': city?.toJson(),
    'method': method.name,
    'asr': asr.name,
    'highLatitude': highLatitude?.name,
    'minutes': {
      for (final MapEntry(:key, :value) in minutes.entries) key.name: value,
    },
    'hijriShift': hijriShift,
    'showHijri': showHijri,
    'jumuah': jumuah,
    'askCongregation': askCongregation,
    'ramadanMode': ramadanMode,
    'ramadanStart': ramadanStart?.toString(),
    'ramadanDays': ramadanDays,
    'makeupPace': makeupPace,
  };

  PrayerSettings copyWith({
    City? city,
    PrayerMethod? method,
    AsrRule? asr,
    HighLatitudeRule? Function()? highLatitude,
    Map<Prayer, int>? minutes,
    int? hijriShift,
    bool? showHijri,
    bool? jumuah,
    bool? askCongregation,
    bool? ramadanMode,
    Day? Function()? ramadanStart,
    int? ramadanDays,
    int? makeupPace,
  }) => PrayerSettings(
    city: city ?? this.city,
    method: method ?? this.method,
    asr: asr ?? this.asr,
    highLatitude: highLatitude == null ? this.highLatitude : highLatitude(),
    minutes: minutes ?? this.minutes,
    hijriShift: hijriShift ?? this.hijriShift,
    showHijri: showHijri ?? this.showHijri,
    jumuah: jumuah ?? this.jumuah,
    askCongregation: askCongregation ?? this.askCongregation,
    ramadanMode: ramadanMode ?? this.ramadanMode,
    ramadanStart: ramadanStart == null ? this.ramadanStart : ramadanStart(),
    ramadanDays: ramadanDays ?? this.ramadanDays,
    makeupPace: makeupPace ?? this.makeupPace,
  );

  @override
  bool operator ==(Object other) =>
      other is PrayerSettings && '${other.toJson()}' == '${toJson()}';

  @override
  int get hashCode => '${toJson()}'.hashCode;
}

/// The times of one day in minutes after its midnight. Isha may come after
/// the next midnight, and is then over 1440.
@immutable
class PrayerDay {
  const PrayerDay({
    required this.starts,
    required this.sunrise,
    required this.nextFajr,
  });

  final Map<Prayer, int> starts;
  final int sunrise;

  /// Fajr of the next day, over 1440.
  final int nextFajr;

  int of(Prayer prayer) => starts[prayer]!;

  /// When the time of [prayer] is over. Isha lasts until the next Fajr.
  int endOf(Prayer prayer) => switch (prayer) {
    Prayer.fajr => sunrise,
    Prayer.dhuhr => of(Prayer.asr),
    Prayer.asr => of(Prayer.maghrib),
    Prayer.maghrib => of(Prayer.isha),
    Prayer.isha => nextFajr,
  };

  int get sunset => of(Prayer.maghrib);
}

/// Works out prayer times on the phone, in the clock time of the city (P1).
class PrayerTimes {
  PrayerTimes(this.settings, this._zone)
    : _city = settings.city!,
      _params = _paramsOf(settings);

  final PrayerSettings settings;
  final ZoneRules _zone;
  final City _city;
  final adhan.CalculationParameters _params;
  final _days = <Day, PrayerDay>{};

  static adhan.CalculationParameters _paramsOf(PrayerSettings settings) {
    final params = switch (settings.method) {
      PrayerMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
      PrayerMethod.karachi => adhan.CalculationMethodParameters.karachi(),
      PrayerMethod.muslimWorldLeague =>
        adhan.CalculationMethodParameters.muslimWorldLeague(),
      PrayerMethod.egypt => adhan.CalculationMethodParameters.egyptian(),
      PrayerMethod.isna => adhan.CalculationMethodParameters.northAmerica(),
    };
    return params.copyWith(
      madhab: switch (settings.asr) {
        AsrRule.standard => adhan.Madhab.shafi,
        AsrRule.hanafi => adhan.Madhab.hanafi,
      },
      highLatitudeRule: switch (settings.usedHighLatitude) {
        HighLatitudeRule.middleOfNight =>
          adhan.HighLatitudeRule.middleOfTheNight,
        HighLatitudeRule.seventhOfNight =>
          adhan.HighLatitudeRule.seventhOfTheNight,
        HighLatitudeRule.twilightAngle => adhan.HighLatitudeRule.twilightAngle,
      },
      // Where the sun does not rise or set, the nearest day that has both.
      polarCircleResolution: adhan.PolarCircleResolution.aqrabYaum,
    );
  }

  PrayerDay on(Day day) => _days[day] ??= _workOut(day);

  PrayerDay _workOut(Day day) {
    final times = _raw(day);
    int minute(DateTime utc) => minutesInto(day, utc, _zone);
    int by(Prayer prayer) => settings.minutes[prayer] ?? 0;
    // Umm al-Qura gives half an hour more between Maghrib and Isha in
    // Ramadan.
    final longer =
        settings.method == PrayerMethod.ummAlQura &&
            (settings.isRamadan(day) ||
                settings.hijriOf(day)?.month == HijriDate.ramadan)
        ? 30
        : 0;
    final isha = minute(times.isha) + by(Prayer.isha) + longer;
    return PrayerDay(
      starts: {
        Prayer.fajr: minute(times.fajr) + by(Prayer.fajr),
        Prayer.dhuhr: minute(times.dhuhr) + by(Prayer.dhuhr),
        Prayer.asr: minute(_asr(day, times)) + by(Prayer.asr),
        Prayer.maghrib: minute(times.maghrib) + by(Prayer.maghrib),
        Prayer.isha: isha,
      },
      sunrise: minute(times.sunrise),
      // In a northern summer both can fall on the middle of the night.
      nextFajr: math.max(
        isha,
        minute(_raw(day.addDays(1)).fajr) + by(Prayer.fajr),
      ),
    );
  }

  /// When a shadow is as long as the thing and its noon shadow together, or
  /// twice the thing for Hanafi.
  ///
  /// The package takes the sun's height from the midnight before. In a
  /// northern winter that is some minutes off, so it is worked out here.
  DateTime _asr(Day day, adhan.PrayerTimes times) {
    double rad(double degrees) => degrees * math.pi / 180;
    final latitude = rad(_city.latitude);
    final midnight = DateTime.utc(day.year, day.month, day.day);
    DateTime at(double hours) =>
        midnight.add(Duration(seconds: (hours * 3600).round()));

    var noon = 12 - _city.longitude / 15;
    noon -= _Sun.at(at(noon)).ahead;
    final atNoon = (latitude - _Sun.at(at(noon)).height).abs();
    final things = settings.asr == AsrRule.hanafi ? 2 : 1;
    final altitude = math.atan(1 / (things + math.tan(atNoon)));
    var asr = noon + 3;
    for (var i = 0; i < 3; i++) {
      final sun = _Sun.at(at(asr));
      final cosine =
          (math.sin(altitude) - math.sin(latitude) * math.sin(sun.height)) /
          (math.cos(latitude) * math.cos(sun.height));
      if (!(cosine.abs() <= 1)) return _nearAsr(times);
      asr =
          12 -
          _city.longitude / 15 -
          sun.ahead +
          math.acos(cosine) * 12 / math.pi;
    }
    final found = at(asr);
    // Without a real noon the nearest usable day is better.
    return atNoon < math.pi / 2 &&
            found.isAfter(times.dhuhr) &&
            found.isBefore(times.maghrib)
        ? DateTime.utc(
            found.year,
            found.month,
            found.day,
            found.hour,
            found.minute + (found.second >= 30 ? 1 : 0),
          )
        : _nearAsr(times);
  }

  /// For days without a real noon.
  static DateTime _nearAsr(adhan.PrayerTimes times) =>
      times.asr.isAfter(times.dhuhr) && times.asr.isBefore(times.maghrib)
      ? times.asr
      : times.dhuhr.add(times.maghrib.difference(times.dhuhr) ~/ 2);

  adhan.PrayerTimes _raw(Day day) => adhan.PrayerTimes(
    date: DateTime.utc(day.year, day.month, day.day),
    coordinates: adhan.Coordinates(_city.latitude, _city.longitude),
    calculationParameters: _params,
  );
}

/// Where the sun is, by the short formulas of the Astronomical Almanac.
class _Sun {
  const _Sun(this.height, this.ahead);

  factory _Sun.at(DateTime utc) {
    double rad(double degrees) => degrees * math.pi / 180;
    final days = utc.difference(DateTime.utc(2000, 1, 1, 12)).inSeconds / 86400;
    final anomaly = rad(357.529 + 0.98560028 * days);
    final mean = 280.459 + 0.98564736 * days;
    final longitude = rad(
      mean + 1.915 * math.sin(anomaly) + 0.020 * math.sin(2 * anomaly),
    );
    final tilt = rad(23.439 - 0.00000036 * days);
    final right =
        math.atan2(math.cos(tilt) * math.sin(longitude), math.cos(longitude)) *
        12 /
        math.pi;
    // Both turn around many times, but their difference is small.
    final ahead = (mean / 15 - right + 12) % 24 - 12;
    return _Sun(math.asin(math.sin(tilt) * math.sin(longitude)), ahead);
  }

  /// Above the equator, in radians.
  final double height;

  /// Hours that a sundial is ahead of a clock.
  final double ahead;
}

/// What decides how prayers look at this moment.
@immutable
class PrayerClock {
  const PrayerClock({
    required this.settings,
    this.times,
    this.isBeforeFajr = false,
  });

  /// [now] is in UTC, and [today] is the doer's day in [zone].
  factory PrayerClock.at(
    DateTime now,
    PrayerSettings settings,
    PrayerTimes? times, {
    required Day today,
    required ZoneRules zone,
  }) => PrayerClock(
    settings: settings,
    times: times,
    isBeforeFajr:
        minutesInto(today, now, zone) <
        (times?.on(today).of(Prayer.fajr) ?? Prayer.fajr.usual),
  );

  final PrayerSettings settings;

  /// Null until a city is chosen.
  final PrayerTimes? times;

  /// Isha of yesterday can still be prayed.
  final bool isBeforeFajr;

  @override
  bool operator ==(Object other) =>
      other is PrayerClock &&
      other.settings == settings &&
      identical(other.times, times) &&
      other.isBeforeFajr == isBeforeFajr;

  @override
  int get hashCode => Object.hash(settings, isBeforeFajr);
}

/// How a prayer that was done was prayed (P3). "Missed" and "not required"
/// come from the day itself.
enum PrayedHow { onTime, inCongregation, late }

/// [minutes] is when it was done, counted from the midnight of its day.
PrayedHow prayedHow(
  Prayer prayer,
  PrayerDay day,
  int minutes, {
  required bool inCongregation,
}) => minutes >= day.endOf(prayer)
    ? PrayedHow.late
    : inCongregation
    ? PrayedHow.inCongregation
    : PrayedHow.onTime;
