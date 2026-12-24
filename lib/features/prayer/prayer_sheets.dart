import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Such as "+2" and "\u22121". The invisible marks keep the sign first in
/// Urdu.
String signedText(int number) => switch (number) {
  > 0 => '\u2066+$number\u2069',
  < 0 => '\u2066\u2212${-number}\u2069',
  _ => '0',
};

/// Moves each prayer by a few minutes (`adjust`, P2).
Future<void> showAdjustSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: AppText.of(context).adjustMinutes,
  builder: (_) => const _AdjustSheet(),
);

class _AdjustSheet extends ConsumerStatefulWidget {
  const _AdjustSheet();

  @override
  ConsumerState<_AdjustSheet> createState() => _AdjustSheetState();
}

class _AdjustSheetState extends ConsumerState<_AdjustSheet> {
  late final Map<Prayer, int> _minutes = {
    for (final prayer in Prayer.values)
      prayer: ref.read(prayerSettingsProvider).minutes[prayer] ?? 0,
  };

  /// One more, and after the most again from the least.
  void _next(Prayer prayer) => setState(() {
    final now = _minutes[prayer]!;
    _minutes[prayer] = now >= PrayerSettings.maxMinutes
        ? -PrayerSettings.maxMinutes
        : now + 1;
  });

  Future<void> _save() async {
    await ref
        .read(prayerStoreProvider)
        .change(
          (now) => now.copyWith(
            minutes: {
              for (final MapEntry(:key, :value) in _minutes.entries)
                if (value != 0) key: value,
            },
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        RowGroup([
          for (final prayer in Prayer.values)
            RowEntry(
              title: prayerName(text, prayer),
              value: text.signedMinutes(signedText(_minutes[prayer]!)),
              isInfo: true,
              onTap: () => _next(prayer),
            ),
        ]),
        FilledWideButton(label: text.save, onTap: _save),
      ],
    );
  }
}

/// Moves the Hijri date to the local moon sighting (`hijri`, P4).
Future<void> showHijriSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: AppText.of(context).hijriDate,
  builder: (_) => const _HijriSheet(),
);

class _HijriSheet extends ConsumerStatefulWidget {
  const _HijriSheet();

  @override
  ConsumerState<_HijriSheet> createState() => _HijriSheetState();
}

class _HijriSheetState extends ConsumerState<_HijriSheet> {
  late int _shift = ref.read(prayerSettingsProvider).hijriShift;

  Future<void> _save() async {
    await ref
        .read(prayerStoreProvider)
        .change((now) => now.copyWith(hijriShift: _shift));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    final date = ref
        .watch(prayerSettingsProvider)
        .copyWith(hijriShift: _shift)
        .hijriOf(ref.watch(todayProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Text(text.moonSightingDiffersByPlaceCorrectThe, style: quiet),
        SegmentRow<int>(
          choices: [
            for (
              var shift = -PrayerSettings.maxShift;
              shift <= PrayerSettings.maxShift;
              shift++
            )
              (shift, signedText(shift)),
          ],
          selected: _shift,
          onSelect: (shift) => setState(() => _shift = shift),
        ),
        if (date != null)
          Text(text.todayIs(hijriText(text, date)), style: quiet),
        FilledWideButton(label: text.save, onTap: _save),
      ],
    );
  }
}
