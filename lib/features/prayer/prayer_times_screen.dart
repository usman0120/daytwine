import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/city.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/features/prayer/cities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

String methodName(AppText text, PrayerMethod method) => switch (method) {
  PrayerMethod.ummAlQura => text.ummAlQura,
  PrayerMethod.karachi => text.karachi,
  PrayerMethod.muslimWorldLeague => text.muslimWorldLeague,
  PrayerMethod.egypt => text.egypt,
  PrayerMethod.isna => text.isna,
};

/// City, method and today's times (`prayset`, P1, P2).
class PrayerTimesScreen extends ConsumerStatefulWidget {
  const PrayerTimesScreen({this.isFirstUse = false, super.key});

  /// The first-use screens go on with reminders.
  final bool isFirstUse;

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen> {
  final _name = TextEditingController();
  bool _searches = false;
  bool _looksForPlace = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_searches) unawaited(_showCity());
  }

  Future<void> _showCity() async {
    final language = AppText.of(context).localeName;
    final saved = await ref.read(prayerStoreProvider).read();
    if (!mounted || _searches) return;
    _name.text = saved.city?.nameIn(language) ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _choose(City city) async {
    final text = AppText.of(context);
    FocusScope.of(context).unfocus();
    await ref.read(prayerStoreProvider).change((now) {
      if (now.city?.country == city.country) return now.copyWith(city: city);
      // Another country usually follows another method.
      final usual = PrayerSettings.usualFor(city);
      return now.copyWith(
        city: city,
        method: usual.method,
        asr: usual.asr,
        highLatitude: () => null,
      );
    });
    if (!mounted) return;
    setState(() => _searches = false);
    _name.text = city.nameIn(text.localeName);
    showNotice(context, text.citySetTo(city.nameIn(text.localeName)));
  }

  Future<void> _findPlace() async {
    setState(() => _looksForPlace = true);
    final place = await ref.read(phoneProvider).roughPlace();
    final cities = place == null
        ? null
        : await ref.read(cityListProvider.future);
    if (!mounted) return;
    setState(() => _looksForPlace = false);
    if (cities == null) {
      showNotice(context, AppText.of(context).placeNotFound);
    } else {
      await _choose(cities.nearest(place!.latitude, place.longitude));
    }
  }

  void _change(PrayerSettings Function(PrayerSettings now) change) =>
      unawaited(ref.read(prayerStoreProvider).change(change));

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    // Kept while this page is open, so typing finds cities at once.
    final cities = ref.watch(cityListProvider).value;
    final found = _searches && cities != null
        ? cities.search(_name.text)
        : const <City>[];
    final countries = ref.watch(countriesProvider).value ?? const {};
    final day = ref.watch(prayerTimesProvider)?.on(ref.watch(todayProvider));
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    String clock(int minutes) => clockText(
      MaterialLocalizations.of(context),
      minutes % (24 * 60),
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return AppPage(
      title: text.prayerTimes,
      subtitle: text.calculatedOnYourPhone,
      buttons: [
        FilledWideButton(
          label: text.theseLookRight,
          onTap: settings.city == null
              ? null
              : widget.isFirstUse
              ? () => context.push('/start/remask')
              : () => context.pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.city,
            controller: _name,
            hint: text.typeYourCity,
            maxLength: 60,
            onChanged: (_) => setState(() => _searches = true),
          ),
          if (found.isNotEmpty)
            RowGroup([
              for (final city in found)
                RowEntry(
                  title: city.nameIn(text.localeName),
                  detail: switch (countries[city.country]) {
                    (final english, final urdu) =>
                      text.localeName == 'ur' ? urdu : english,
                    null => city.country,
                  },
                  onTap: () => _choose(city),
                ),
            ])
          else if (_searches && cities != null && _name.text.trim().isNotEmpty)
            Text(text.cityNotFound, style: quiet),
          OutlineWideButton(
            label: text.useMyApproximateLocation,
            onTap: _looksForPlace ? null : _findPlace,
          ),
          SectionTitle(text.calculationMethod),
          ChipRow([
            for (final method in PrayerMethod.values)
              (
                label: methodName(text, method),
                selected: method == settings.method,
                onTap: () => _change((now) => now.copyWith(method: method)),
              ),
          ]),
          SectionTitle(text.asr),
          SegmentRow<AsrRule>(
            choices: [
              (AsrRule.standard, text.standard),
              (AsrRule.hanafi, text.hanafi),
            ],
            selected: settings.asr,
            onSelect: (asr) => _change((now) => now.copyWith(asr: asr)),
          ),
          if (settings.isFarNorthOrSouth) ...[
            SectionTitle(text.farFromTheEquator),
            ChipRow([
              for (final (rule, name) in [
                (HighLatitudeRule.seventhOfNight, text.seventhOfNight),
                (HighLatitudeRule.middleOfNight, text.middleOfNight),
                (HighLatitudeRule.twilightAngle, text.byTwilightAngle),
              ])
                (
                  label: name,
                  selected: rule == settings.usedHighLatitude,
                  onTap: () =>
                      _change((now) => now.copyWith(highLatitude: () => rule)),
                ),
            ]),
            Text(text.farFromTheEquatorWhy, style: quiet),
          ],
          SectionTitle(text.today),
          if (day == null)
            Text(text.chooseCityFirst, style: quiet)
          else ...[
            RowGroup([
              for (final prayer in Prayer.values)
                RowEntry(
                  dot: RoutineColour.indigo.fill,
                  title: prayerName(text, prayer),
                  value: clock(day.of(prayer)),
                  isInfo: true,
                ),
            ]),
            Text(text.compareWithYourMosqueYouCanAdjust, style: quiet),
          ],
        ],
      ),
    );
  }
}
