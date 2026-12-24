import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What Android allows now. It is asked again whenever the app comes back.
typedef ReminderChecks = ({bool allowed, bool exact, bool battery});

final FutureProvider<ReminderChecks> reminderChecksProvider =
    FutureProvider.autoDispose<ReminderChecks>((ref) async {
      ref.watch(nowProvider);
      final alarms = ref.watch(alarmsProvider);
      return (
        allowed: await alarms.areAllowed(),
        exact: await alarms.areExact(),
        battery: !await alarms.isBatteryLimited(),
      );
    });

/// Asks Android for what a new reminder needs, and only then (R13).
///
/// The question about exact times comes once, with its reason first.
Future<void> askForReminders(
  BuildContext context,
  WidgetRef ref, {
  required bool exact,
}) async {
  final alarms = ref.read(alarmsProvider);
  final settings = ref.read(settingsStoreProvider);
  if (!await alarms.askToAllow() || !exact) return;
  if (await alarms.areExact()) return;
  if ((await settings.read()).askedForExactTime || !context.mounted) return;
  await settings.change((now) => now.copyWith(askedForExactTime: true));
  if (!context.mounted) return;
  final yes = await showAppSheet<bool>(
    context,
    title: AppText.of(context).exactTimeQuestion,
    builder: (context) {
      final text = AppText.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Text(
            text.exactTimeReason,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          FilledWideButton(
            label: text.allowExactTime,
            onTap: () => Navigator.of(context).pop(true),
          ),
          OutlineWideButton(
            label: text.notNow,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      );
    },
  );
  if (yes ?? false) await alarms.askForExact();
}
