import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether this phone lets reminders come on time (`remcheck`).
class ReminderCheckScreen extends ConsumerWidget {
  const ReminderCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final alarms = ref.watch(alarmsProvider);
    final checks = ref.watch(reminderChecksProvider).value;

    RowEntry check(
      AppIcon icon,
      String title, {
      required bool? isOk,
      required Future<void> Function() fix,
      String? detail,
      String? problem,
    }) => RowEntry(
      icon: icon,
      title: title,
      detail: isOk ?? true ? detail : problem ?? detail,
      value: switch (isOk) {
        null => null,
        true => text.ok,
        false => text.notAllowedYet,
      },
      isInfo: isOk ?? true,
      onTap: isOk ?? true
          ? null
          : () async {
              await fix();
              ref.invalidate(reminderChecksProvider);
            },
    );

    return AppPage(
      title: text.reminderCheck,
      buttons: [
        FilledWideButton(
          label: text.sendATestReminder,
          onTap: () async {
            if (!await alarms.askToAllow()) {
              // Android asks only twice. After that its settings decide.
              await alarms.openReminderSettings();
              return;
            }
            await ref.read(reminderSyncProvider).test();
            ref.invalidate(reminderChecksProvider);
            if (context.mounted) {
              showNotice(context, text.aTestReminderWillArrive);
            }
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            check(
              AppIcon.bell,
              text.notificationsAllowed,
              isOk: checks?.allowed,
              fix: () async {
                if (!await alarms.askToAllow()) {
                  await alarms.openReminderSettings();
                }
              },
            ),
            check(
              AppIcon.clock,
              text.exactTimeAllowed,
              isOk: checks?.exact,
              problem: text.mayComeLate,
              fix: alarms.askForExact,
            ),
            check(
              AppIcon.pause,
              text.batteryLimits,
              detail: text.somePhonesStopRemindersToSaveBattery,
              isOk: checks?.battery,
              fix: alarms.openBatterySettings,
            ),
          ]),
          NoteBox(
            icon: AppIcon.warning,
            text: text.onXiaomiOppoAndHuaweiPhonesAlso,
          ),
        ],
      ),
    );
  }
}
