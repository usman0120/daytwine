import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/features/prayer/makeup_screen.dart';
import 'package:daytwine/features/prayer/prayer_sheets.dart';
import 'package:daytwine/features/prayer/prayer_times_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Method, minutes, Hijri date, Friday and Ramadan (`prays`, P2 to P6).
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final isOn = ref.watch(prayerPackProvider).value ?? false;
    final date = settings.hijriOf(ref.watch(todayProvider));
    final left = isOn ? ref.watch(makeupLeftProvider) : null;

    VoidCallback change(PrayerSettings Function(PrayerSettings now) change) =>
        () => unawaited(ref.read(prayerStoreProvider).change(change));
    return AppPage(
      title: text.prayerAndHijri,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry(
              icon: AppIcon.moon,
              title: text.cityAndMethod,
              detail: switch (settings.city) {
                null => text.chooseYourCity,
                final city => text.twoDetails(
                  city.nameIn(text.localeName),
                  methodName(text, settings.method),
                ),
              },
              onTap: () => context.push('/settings/prayset'),
            ),
            RowEntry(
              icon: AppIcon.clock,
              title: text.adjustMinutes,
              detail: settings.minutes.isEmpty
                  ? text.noChanges
                  : text.timesAdjusted(settings.minutes.length),
              onTap: () => showAdjustSheet(context),
            ),
            if (date != null)
              RowEntry(
                icon: AppIcon.calendar,
                title: text.hijriDate,
                detail: settings.hijriShift == 0
                    ? text.hijriNoCorrection(hijriText(text, date))
                    : text.hijriCorrected(
                        hijriText(text, date),
                        signedText(settings.hijriShift),
                      ),
                onTap: () => showHijriSheet(context),
              ),
          ]),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.calendar,
              title: text.showHijriDate,
              isOn: settings.showHijri,
              onTap: change((s) => s.copyWith(showHijri: !s.showHijri)),
            ),
            RowEntry.toggle(
              icon: AppIcon.people,
              title: text.jumuahOnFridays,
              detail: text.inPlaceOfDhuhr,
              isOn: settings.jumuah,
              onTap: change((s) => s.copyWith(jumuah: !s.jumuah)),
            ),
            RowEntry.toggle(
              icon: AppIcon.people,
              title: text.askAboutCongregation,
              detail: text.aSmallExtraStep,
              isOn: settings.askCongregation,
              onTap: change(
                (s) => s.copyWith(askCongregation: !s.askCongregation),
              ),
            ),
            RowEntry.toggle(
              icon: AppIcon.moon,
              title: text.ramadanMode,
              detail: text.asksYouBeforeItStarts,
              isOn: settings.ramadanMode,
              onTap: change((s) => s.copyWith(ramadanMode: !s.ramadanMode)),
            ),
          ]),
          RowGroup([
            if (isOn)
              RowEntry(
                icon: AppIcon.star,
                title: text.makeUpPrayers,
                detail: left == null ? null : text.left('$left'),
                onTap: () => context.push('/calendar/makeup'),
              ),
            RowEntry(
              icon: AppIcon.lock,
              title: text.pausePrayersAndFasts,
              detail: text.privateToYou,
              onTap: () => context.push('/calendar/ramadan'),
            ),
          ]),
          if (isOn)
            Text(
              text.youCanTurnTheWholePrayerPart,
              style: context.sizes.body.copyWith(color: context.palette.quiet),
            )
          else
            RowGroup([
              RowEntry(
                icon: AppIcon.grid,
                title: text.addPrayersFirst,
                onTap: () => context.push('/today/pack?id=muslim'),
              ),
            ]),
        ],
      ),
    );
  }
}
