import 'dart:convert';
import 'dart:io';

import 'package:daytwine/core/named_zone.dart';
import 'package:daytwine/domain/city.dart';
import 'package:daytwine/domain/hijri.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

class _Fixed implements ZoneRules {
  const _Fixed(this.offset);
  final Duration offset;
  @override
  Duration offsetAt(DateTime utc) => offset;
}

const riyadh = City(
  name: 'Riyadh',
  country: 'SA',
  latitude: 24.688,
  longitude: 46.722,
  zone: 'Asia/Riyadh',
);
const london = City(
  name: 'London',
  country: 'GB',
  latitude: 51.509,
  longitude: -0.126,
  zone: 'Europe/London',
);
const oslo = City(
  name: 'Oslo',
  country: 'NO',
  latitude: 59.913,
  longitude: 10.746,
  zone: 'Europe/Oslo',
);
const tromso = City(
  name: 'Tromsø',
  country: 'NO',
  latitude: 69.649,
  longitude: 18.956,
  zone: 'Europe/Oslo',
);

PrayerTimes timesOf(City city, [PrayerSettings? settings]) => PrayerTimes(
  settings ?? PrayerSettings.usualFor(city),
  NamedZone(city.zone),
);

String clock(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

int minutesOf(String text) =>
    int.parse(text.substring(0, 2)) * 60 + int.parse(text.substring(3));

void main() {
  final published = (jsonDecode(
    File('test/domain/fixtures/prayer_times.json').readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();

  test('there are at least 12 cities in 4 seasons', () {
    expect(published.map((p) => p['city']).toSet().length, greaterThan(12));
    expect(published.length, greaterThanOrEqualTo(48));
  });

  for (final p in published) {
    test('${p['city']} on ${p['day']} is within 2 minutes (P1)', () {
      final offset = RegExp(r'([+-])(\d\d):(\d\d)')
          .firstMatch(p['offset']! as String)!;
      final sign = offset[1] == '-' ? -1 : 1;
      final times = PrayerTimes(
        PrayerSettings(
          city: City(
            name: '',
            country: '',
            latitude: (p['lat']! as num).toDouble(),
            longitude: (p['lon']! as num).toDouble(),
            zone: '',
          ),
          method: switch (p['method']) {
            'mwl' => PrayerMethod.muslimWorldLeague,
            final name => PrayerMethod.values.byName(name! as String),
          },
          asr: p['hanafi']! as bool ? AsrRule.hanafi : AsrRule.standard,
        ),
        _Fixed(
          Duration(
            hours: sign * int.parse(offset[2]!),
            minutes: sign * int.parse(offset[3]!),
          ),
        ),
      ).on(d(p['day']! as String));
      final ours = [
        times.of(Prayer.fajr),
        times.sunrise,
        times.of(Prayer.dhuhr),
        times.of(Prayer.asr),
        times.of(Prayer.maghrib),
        times.of(Prayer.isha),
      ];
      final theirs = [
        // The calculator behind these takes the sun of the day before for
        // Asr, which shows only in Oslo. Asr has its own test below.
        for (final text in (p['times']! as List).cast<String?>())
          if (text == null) null else minutesOf(text),
      ];
      for (var i = 0; i < 6; i++) {
        if (theirs[i] case final minutes?) {
          expect(
            (ours[i] - minutes).abs(),
            lessThanOrEqualTo(2),
            reason: '${ours.map(clock)} is not ${p['times']}',
          );
        }
      }
    });
  }

  test('Asr matches the tables of six authorities (P1)', () {
    // The last minutes that an authority adds on purpose, to be safe.
    const added = {
      'Ankara-Turkey': 4,
      'Dubai-Gulf': 3,
      'Jakarta-Indonesia': 2,
      'Singapore-Singapore': 1,
    };
    for (final p in jsonDecode(
      File('test/domain/fixtures/asr_tables.json').readAsStringSync(),
    ) as List) {
      final row = p as Map<String, Object?>;
      final city = City(
        name: '',
        country: '',
        latitude: (row['lat']! as num).toDouble(),
        longitude: (row['lon']! as num).toDouble(),
        zone: row['zone']! as String,
      );
      final ours = timesOf(
        city,
        PrayerSettings(
          city: city,
          asr: row['hanafi']! as bool ? AsrRule.hanafi : AsrRule.standard,
        ),
      ).on(d(row['day']! as String)).of(Prayer.asr);
      expect(
        (ours + (added[row['table']] ?? 0) - minutesOf(row['asr']! as String))
            .abs(),
        lessThanOrEqualTo(2),
        reason: '$row, ours ${clock(ours)}',
      );
    }
  });

  test('every day of a year is in order, also in the far north (P2)', () {
    for (final city in [riyadh, london, oslo, tromso]) {
      for (final rule in HighLatitudeRule.values) {
        final times = timesOf(
          city,
          PrayerSettings.usualFor(city).copyWith(highLatitude: () => rule),
        );
        for (var i = 0; i < 365; i += 3) {
          final day = times.on(d('2027-01-01').addDays(i));
          final order = [
            day.of(Prayer.fajr),
            day.sunrise,
            for (final prayer in Prayer.values.skip(1)) day.of(prayer),
            day.nextFajr,
          ];
          expect(
            order,
            [...order]..sort(),
            reason: '${city.name}, $rule, day $i: ${order.map(clock)}',
          );
          expect(day.nextFajr, greaterThan(24 * 60 - 60));
        }
      }
    }
  });

  test('London in June and Oslo in December are usable (P2)', () {
    final june = timesOf(london).on(d('2027-06-21'));
    // Fajr would otherwise not come at all.
    expect(clock(june.of(Prayer.fajr)), startsWith('03:'));
    expect(clock(june.of(Prayer.isha)), startsWith('22:'));
    final december = timesOf(oslo).on(d('2027-12-21'));
    expect(clock(december.of(Prayer.dhuhr)), startsWith('12:'));
    expect(
      december.of(Prayer.maghrib) - december.sunrise,
      inInclusiveRange(5 * 60, 7 * 60),
    );
  });

  test('minutes can be added by hand (P2)', () {
    final plain = timesOf(riyadh).on(d('2027-01-26'));
    final moved = timesOf(
      riyadh,
      PrayerSettings.usualFor(riyadh)
          .copyWith(minutes: {Prayer.fajr: 3, Prayer.isha: -5}),
    ).on(d('2027-01-26'));
    expect(moved.of(Prayer.fajr), plain.of(Prayer.fajr) + 3);
    expect(moved.nextFajr, plain.nextFajr + 3);
    expect(moved.of(Prayer.isha), plain.of(Prayer.isha) - 5);
    expect(moved.of(Prayer.asr), plain.of(Prayer.asr));
  });

  test('Isha of Umm al-Qura is two hours after Maghrib in Ramadan', () {
    final times = timesOf(riyadh);
    int gap(String day) =>
        times.on(d(day)).of(Prayer.isha) - times.on(d(day)).of(Prayer.maghrib);
    expect(gap('2027-02-07'), 90);
    expect(gap('2027-02-08'), 120);
    expect(gap('2027-03-08'), 120);
    expect(gap('2027-03-10'), 90);
  });

  test('the clock of every listed city is known', () {
    final lines = utf8
        .decode(gzip.decode(File('assets/cities.tsv.gz').readAsBytesSync()))
        .trim()
        .split('\n');
    final zones = {for (final line in lines) line.split('\t')[6]};
    expect(zones.length, greaterThan(300));
    for (final zone in zones) {
      expect(() => NamedZone.orThrow(zone), returnsNormally, reason: zone);
    }
  });

  test('a time ends when the next begins', () {
    final day = timesOf(riyadh).on(d('2027-01-26'));
    expect(day.endOf(Prayer.fajr), day.sunrise);
    expect(day.endOf(Prayer.asr), day.of(Prayer.maghrib));
    expect(day.endOf(Prayer.isha), day.nextFajr);
    expect(day.nextFajr, greaterThan(24 * 60));
  });

  test('the usual method follows the country', () {
    City of(String country) =>
        City(name: '', country: country, latitude: 0, longitude: 0, zone: '');
    expect(PrayerSettings.usualFor(of('PK')).method, PrayerMethod.karachi);
    expect(PrayerSettings.usualFor(of('PK')).asr, AsrRule.hanafi);
    expect(PrayerSettings.usualFor(of('SA')).method, PrayerMethod.ummAlQura);
    expect(PrayerSettings.usualFor(of('US')).method, PrayerMethod.isna);
    expect(
      PrayerSettings.usualFor(of('GB')).method,
      PrayerMethod.muslimWorldLeague,
    );
  });

  test('the settings can be saved and read back', () {
    final settings = PrayerSettings.usualFor(london).copyWith(
      highLatitude: () => HighLatitudeRule.twilightAngle,
      minutes: {Prayer.asr: -2},
      hijriShift: 1,
      showHijri: false,
      jumuah: false,
      askCongregation: false,
      ramadanMode: false,
      ramadanStart: () => d('2027-02-08'),
      ramadanDays: 29,
      makeupPace: 3,
    );
    final json =
        jsonDecode(jsonEncode(settings.toJson())) as Map<String, Object?>;
    expect(PrayerSettings.fromJson(json), settings);
    expect(PrayerSettings.fromJson(const {}), const PrayerSettings());
    expect(
      PrayerSettings.fromJson(const {
        'hijriShift': 9,
        'minutes': {'fajr': 90},
        'makeupPace': 0,
      }),
      const PrayerSettings(hijriShift: 2, minutes: {Prayer.fajr: 5}),
    );
  });

  group('Hijri date (P4)', () {
    test('matches the Umm al-Qura calendar', () {
      expect(HijriDate.of(d('2027-01-26')), const HijriDate(1448, 8, 18));
      expect(HijriDate.of(d('2027-02-08')), const HijriDate(1448, 9, 1));
      expect(HijriDate.of(d('2017-09-21')), const HijriDate(1439, 1, 1));
      expect(HijriDate.of(d('2017-09-20')), isNull);
      expect(HijriDate.of(d('2090-01-01')), isNull);
    });

    test('can be corrected by two days', () {
      expect(
        HijriDate.of(d('2027-02-07'), shift: 1),
        const HijriDate(1448, 9, 1),
      );
      expect(
        HijriDate.of(d('2027-02-08'), shift: -2),
        const HijriDate(1448, 8, 29),
      );
    });

    test('goes back to the same day', () {
      for (var i = 0; i < 2000; i += 7) {
        final day = d('2026-01-01').addDays(i);
        for (final shift in [-2, 0, 2]) {
          expect(HijriDate.of(day, shift: shift)!.toDay(shift: shift), day);
        }
      }
      expect(const HijriDate(1600, 1, 1).toDay(), isNull);
    });

    test('moves the expected Ramadan too (P5)', () {
      const settings = PrayerSettings();
      final today = d('2027-01-26');
      expect(settings.expectedRamadan(today), d('2027-02-08'));
      expect(
        settings.copyWith(hijriShift: 1).expectedRamadan(today),
        d('2027-02-07'),
      );
      expect(settings.expectedRamadan(d('2027-02-20')), d('2027-02-08'));
      expect(settings.expectedRamadan(d('2027-04-01')), d('2028-01-28'));
    });

    test('Ramadan runs only once it was confirmed (P5)', () {
      const settings = PrayerSettings();
      expect(settings.isRamadan(d('2027-02-10')), isFalse);
      final begun = settings.copyWith(
        ramadanStart: () => d('2027-02-08'),
        ramadanDays: 29,
      );
      expect(begun.isRamadan(d('2027-02-07')), isFalse);
      expect(begun.isRamadan(d('2027-02-08')), isTrue);
      expect(begun.isRamadan(d('2027-03-08')), isTrue);
      expect(begun.isRamadan(d('2027-03-09')), isFalse);
    });
  });

  group('a time tied to a prayer (R4)', () {
    test('moves daily with the sunset', () {
      final time = SlotTime.decode('maghrib+15');
      final times = timesOf(riyadh);
      final january = times.on(d('2027-01-26'));
      final june = times.on(d('2027-06-26'));
      expect(time.on(january), january.sunset + 15);
      expect(time.on(june), june.sunset + 15);
      expect(time.on(june), greaterThan(time.on(january) + 60));
      expect(time.on(null), time.order);
    });

    test('can be saved and read back', () {
      for (final text in ['fajr', 'maghrib+15', 'isha-10']) {
        expect(SlotTime.decode(text).encode(), text);
      }
      expect(SlotTime.decode('isha-10'), const PrayerTied(Prayer.isha, -10));
      expect(() => SlotTime.decode('zuhr+5'), throwsFormatException);
      expect(() => SlotTime.decode('noon+5'), throwsFormatException);
    });
  });
}
