import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/reminder_card.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:daytwine/features/start/first_use.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Whether reminders would help (`remask`, R13). All of them start off, and
/// nothing is asked of Android before the person says yes.
class AskRemindersScreen extends ConsumerStatefulWidget {
  const AskRemindersScreen({super.key});

  @override
  ConsumerState<AskRemindersScreen> createState() => _AskRemindersScreenState();
}

class _AskRemindersScreenState extends ConsumerState<AskRemindersScreen> {
  bool _water = false;
  bool _evening = false;
  bool _saving = false;

  Future<void> _finish(List<PackRoutine> routines, {required bool ask}) async {
    setState(() => _saving = true);
    if (ask) await ref.read(alarmsProvider).askToAllow();
    await ref
        .read(routineStoreProvider)
        .addFromPack(
          routines,
          today: ref.read(todayProvider),
          reminders: {
            if (ask && _water)
              for (final routine in routines.where(_isWater))
                routine.key: DraftReminder.twoHourly,
          },
        );
    await ref
        .read(settingsStoreProvider)
        .change(
          (s) => s.copyWith(
            started: true,
            finishReminder: ask && _evening ? true : null,
          ),
        );
    if (mounted) context.go('/today');
  }

  static bool _isWater(PackRoutine routine) => routine.key.endsWith('/water');

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final packs = watchPacks(context, ref);
    final picked = ref.watch(pickedPacksProvider);
    final routines = <PackRoutine>[];
    for (final pack in packList(text)) {
      if (!picked.contains(pack.id)) continue;
      for (final routine in packs?[pack.id]?.routines ?? <PackRoutine>[]) {
        // Water is in two packs, and once is enough.
        if (routines.every((r) => r.title != routine.title)) {
          routines.add(routine);
        }
      }
    }
    final ready = packs != null && !_saving;
    return AppPage(
      title: text.wouldRemindersHelp,
      buttons: [
        FilledWideButton(
          label: text.allowReminders,
          onTap: ready ? () => _finish(routines, ask: true) : null,
        ),
        OutlineWideButton(
          label: text.notNow,
          outlined: false,
          onTap: ready ? () => _finish(routines, ask: false) : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          ReminderCard(
            title: text.water,
            detail: countText(text, 6, 8, 'glasses'),
            buttons: ['+${numberText(text, 1)}', text.later],
          ),
          Text(
            text.remindersComeFromYourOwnPhoneEven,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          RowGroup([
            if (routines.any(_isWater))
              RowEntry.toggle(
                icon: AppIcon.bell,
                title: text.waterEvery2Hours,
                isOn: _water,
                onTap: () => setState(() => _water = !_water),
              ),
            RowEntry.toggle(
              icon: AppIcon.moon,
              title: text.eveningFinishYourDay,
              isOn: _evening,
              onTap: () => setState(() => _evening = !_evening),
            ),
          ]),
        ],
      ),
    );
  }
}
