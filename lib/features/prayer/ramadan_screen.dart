import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/stats_row.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:daytwine/features/prayer/prayer_sheets.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/sky_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _pack = 'ramadan';

/// Fasting, suhoor end and iftar (`ramadan`, P5, P7). It begins only when the
/// person confirms the date.
class RamadanScreen extends ConsumerStatefulWidget {
  const RamadanScreen({super.key});

  @override
  ConsumerState<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends ConsumerState<RamadanScreen> {
  /// What the person changed before beginning.
  final _changed = <String, bool>{};
  bool _saving = false;

  Future<void> _begin(Day start, List<PackRoutine> chosen) async {
    setState(() => _saving = true);
    await ref
        .read(ramadanStoreProvider)
        .begin(start, chosen, today: ref.read(todayProvider));
    if (!mounted) return;
    setState(() => _saving = false);
    final text = AppText.of(context);
    showNotice(
      context,
      text.ramadanBegins(dateText(text, start, withYear: false)),
    );
  }

  Future<void> _pause({required bool isPaused}) {
    final store = ref.read(pauseStoreProvider);
    final today = ref.read(todayProvider);
    return isPaused
        ? store.end(today: today, onlyPrayers: true)
        : store.start(today: today, onlyPrayers: true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final settings = ref.watch(prayerSettingsProvider);
    final confirmed = settings.currentRamadan(today);
    final expected = settings.expectedRamadan(today);
    final start = confirmed ?? expected;
    final isPaused = ref.watch(prayerPauseProvider).value ?? false;
    if (start == null) {
      // The calendar in the app ends in the year 1500.
      return AppPage(title: text.ramadan, child: const SizedBox.shrink());
    }
    final shown = today < start ? start : today;
    final times = ref.watch(prayerTimesProvider)?.on(shown);
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    final sunset = times?.sunset ?? Prayer.maghrib.usual;
    String clock(int minutes) => clockText(
      MaterialLocalizations.of(context),
      minutes % (24 * 60),
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final number = shown.daysSince(start) + 1;
    final canBegin =
        confirmed == null &&
        start.daysSince(today) <= 30 &&
        start.daysSince(today) >= -30;
    final pack = watchPacks(context, ref)?[_pack]?.routines ?? const [];
    final hasQuran = (ref.watch(usedPackKeysProvider).value ?? const {})
        .contains('muslim/quran');
    bool isOn(PackRoutine routine) =>
        _changed[routine.key] ??
        // Reading twice a day would count everything twice.
        !(hasQuran && routine.faith == FaithItem.quran);
    final chosen = pack.where(isOn).toList();

    return AppPage(
      title: text.ramadan,
      subtitle: confirmed == null
          ? text.expectedOn(dateText(text, start))
          : dateText(text, start),
      banner: SkyHeader(
        sky: Sky.at(
          sunset - 40,
          sunrise: times?.sunrise ?? 6 * 60,
          sunset: sunset,
        ),
        date: confirmed == null || today < start
            ? text.dayPreview(1)
            : text.dayOfRamadan(number),
        sentence: times == null ? text.ramadan : text.iftarAt(clock(sunset)),
        hasBell: false,
        atTop: false,
      ),
      buttons: [
        if (canBegin)
          FilledWideButton(
            label: text.beginRamadanOn(dateText(text, start, withYear: false)),
            onTap: _saving || pack.isEmpty ? null : () => _begin(start, chosen),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (times == null)
            RowGroup([
              RowEntry(
                icon: AppIcon.moon,
                title: text.chooseYourCity,
                detail: text.chooseCityFirst,
                onTap: () => context.push('/settings/prayset'),
              ),
            ])
          else
            StatsRow([
              (value: clock(times.of(Prayer.fajr)), label: text.suhoorEnds),
              (value: clock(sunset), label: text.iftar),
              (
                value: text.nOfTotal(
                  confirmed == null ? 0 : _fasts(confirmed, settings, today),
                  confirmed == null ? 30 : settings.ramadanDays,
                ),
                label: text.fasts,
              ),
            ]),
          if (confirmed == null) ...[
            RowGroup([
              for (final routine in pack)
                RowEntry.check(
                  dot: RoutineColour.values.byName(routine.colour).fill,
                  title: routine.title,
                  detail: _detail(text, routine.faith, 20),
                  isOn: isOn(routine),
                  onTap: () =>
                      setState(() => _changed[routine.key] = !isOn(routine)),
                ),
            ]),
            Text(text.ramadanAdds, style: quiet),
          ] else if (today >= confirmed)
            const _Today(),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.lock,
              title: text.pauseFastsAndPrayers,
              detail: text.privateNeverShownToAnyone,
              isOn: isPaused,
              onTap: () => unawaited(_pause(isPaused: isPaused)),
            ),
            if (confirmed == null)
              RowEntry(
                icon: AppIcon.moon,
                title: text.startDate,
                detail: text.followYourLocalMoonSighting,
                onTap: () => showHijriSheet(context),
              )
            else
              RowEntry(
                icon: AppIcon.moon,
                title: text.lengthOfRamadan,
                detail: text.followYourLocalMoonSighting,
                value: text.countDays(settings.ramadanDays),
                onTap: () => unawaited(
                  showAppSheet<void>(
                    context,
                    title: text.lengthOfRamadan,
                    builder: (_) => const _LengthSheet(),
                  ),
                ),
              ),
          ]),
        ],
      ),
    );
  }

  int _fasts(Day start, PrayerSettings settings, Day today) {
    final last = start.addDays(settings.ramadanDays - 1);
    final range = (
      from: start,
      to: last < today || today < start ? last : today,
    );
    final routines = ref.watch(routineDaysProvider(range)).value ?? const [];
    var fasts = 0;
    for (final routine in routines) {
      if (routine.faith != FaithItem.fast) continue;
      for (var day = start; day <= range.to; day = day.addDays(1)) {
        if (routine.judge.resultOn(day).status == DayStatus.done) fasts++;
      }
    }
    return fasts;
  }
}

String _detail(AppText text, String? faith, int pages) => switch (faith) {
  FaithItem.fast => text.logAtSunset,
  FaithItem.taraweeh => text.afterIsha,
  _ => text.pagesToday(pages),
};

/// Today's fast, Taraweeh and Quran, to tick here as well as on Today.
class _Today extends ConsumerWidget {
  const _Today();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final rows = rowsOn(today, [
      for (final routine
          in ref.watch(todayRoutinesProvider).value ?? const <RoutineDays>[])
        if (!routine.isArchived &&
            routine.faith != null &&
            routine.prayer == null)
          routine,
    ]);
    if (rows.isEmpty) return const SizedBox.shrink();
    return RowGroup([
      for (final row in rows)
        RowEntry.check(
          dot: colourOf(row.routine).fill,
          title: row.routine.title,
          detail: row.result.status == DayStatus.paused
              ? text.paused
              : _detail(text, row.routine.faith, row.version.target.round()),
          isOn: row.isDone,
          onTap: () {
            final actions = ref.read(todayActionsProvider);
            unawaited(
              row.isDone ? actions.markNotDone(row) : actions.markDone(row),
            );
          },
        ),
    ]);
  }
}

class _LengthSheet extends ConsumerWidget {
  const _LengthSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final store = ref.watch(ramadanStoreProvider);
    final today = ref.watch(todayProvider);
    final days = ref.watch(prayerSettingsProvider).ramadanDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        SegmentRow<int>(
          choices: [
            for (final days in [29, 30]) (days, text.countDays(days)),
          ],
          selected: days,
          onSelect: (days) => unawaited(store.setDays(days, today: today)),
        ),
        OutlineWideButton(
          label: text.itHasNotBegun,
          onTap: () async {
            await store.stop(today: today);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        FilledWideButton(
          label: text.ok,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
