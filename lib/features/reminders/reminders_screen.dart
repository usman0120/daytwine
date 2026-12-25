import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/reminder_card.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How and when reminders come (`rems`).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  Future<void> _offerWidget(BuildContext context, WidgetRef ref) async {
    final text = AppText.of(context);
    if (await ref.read(dayWidgetProvider).offer() || !context.mounted) return;
    showNotice(context, text.widgetByHand);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final clock = DraftWords.of(context).clock;
    final settings = ref.watch(settingsProvider).value;
    final checks = ref.watch(reminderChecksProvider).value;
    if (settings == null) {
      return AppPage(title: text.reminders, child: const SizedBox.shrink());
    }
    void change(AppSettings Function(AppSettings now) change) =>
        unawaited(ref.read(settingsStoreProvider).change(change));

    Future<void> pick(
      int shown,
      AppSettings Function(AppSettings now, int minutes) set,
    ) async {
      final minutes = await pickTime(context, shown);
      if (minutes != null) change((now) => set(now, minutes));
    }

    final toFix = checks == null
        ? 0
        : [
            checks.allowed,
            checks.exact,
            checks.battery,
          ].where((ok) => !ok).length;
    return AppPage(
      title: text.reminders,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry(
              icon: AppIcon.star,
              title: text.reminderCheck,
              detail: checks == null
                  ? ''
                  : toFix == 0
                  ? text.allChecksPassed
                  : text.checksToFix(toFix),
              onTap: () => context.push('/settings/remcheck'),
            ),
          ]),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.bell,
              title: text.sound,
              isOn: settings.sound,
              onTap: () => change((s) => s.copyWith(sound: !s.sound)),
            ),
            RowEntry.toggle(
              icon: AppIcon.bell,
              title: text.vibration,
              isOn: settings.vibration,
              onTap: () => change((s) => s.copyWith(vibration: !s.vibration)),
            ),
            RowEntry.toggle(
              icon: AppIcon.grid,
              title: text.groupRemindersTogether,
              detail: text.when3OrMoreComeAtOnce,
              isOn: settings.groupReminders,
              onTap: () =>
                  change((s) => s.copyWith(groupReminders: !s.groupReminders)),
            ),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.grid,
              title: text.homeScreenWidget,
              detail: text.widgetWhat,
              onTap: () => unawaited(_offerWidget(context, ref)),
            ),
          ]),
          SectionTitle(text.quietHours),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.moon,
              title: text.quietAtNight,
              detail: text.timeRange(
                clock(settings.quietFrom),
                clock(settings.quietTo),
              ),
              isOn: settings.quietAtNight,
              onTap: () =>
                  change((s) => s.copyWith(quietAtNight: !s.quietAtNight)),
            ),
          ]),
          if (settings.quietAtNight)
            ChipRow([
              (
                label: text.quietFromTime(clock(settings.quietFrom)),
                selected: false,
                onTap: () => pick(
                  settings.quietFrom,
                  (s, minutes) => s.copyWith(quietFrom: minutes),
                ),
              ),
              (
                label: text.quietToTime(clock(settings.quietTo)),
                selected: false,
                onTap: () => pick(
                  settings.quietTo,
                  (s, minutes) => s.copyWith(quietTo: minutes),
                ),
              ),
            ]),
          SectionTitle(text.evening),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.clock,
              title: text.finishMyDay,
              detail: clock(settings.finishAt),
              isOn: settings.finishReminder,
              onTap: () async {
                final turnsOn = !settings.finishReminder;
                change((s) => s.copyWith(finishReminder: turnsOn));
                if (turnsOn) {
                  await askForReminders(context, ref, exact: false);
                  ref.invalidate(reminderChecksProvider);
                }
              },
            ),
          ]),
          if (settings.finishReminder)
            ChipRow([
              (
                label: text.reminderAtTime(clock(settings.finishAt)),
                selected: false,
                onTap: () => pick(
                  settings.finishAt,
                  (s, minutes) => s.copyWith(finishAt: minutes),
                ),
              ),
            ]),
          SectionTitle(text.whatTheyLookLike),
          ReminderCard(
            title: text.water,
            detail: countText(text, 6, 10, 'glasses'),
            buttons: ['+${numberText(text, 1)}', text.later],
          ),
        ],
      ),
    );
  }
}
