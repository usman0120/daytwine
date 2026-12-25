import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// App lock, hidden words and who can see what (`privs`).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final settings = ref.watch(currentSettingsProvider);
    return AppPage(
      title: text.privacyAndSecurity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.lock,
              title: text.appLock,
              detail: text.fingerprintFaceOrPin,
              isOn: false,
            ),
            RowEntry.toggle(
              icon: AppIcon.bell,
              title: text.hideWordsInReminders,
              detail: text.showsOnlyYouHaveAReminder,
              isOn: settings.hideReminderText,
              onTap: () => unawaited(
                ref
                    .read(settingsStoreProvider)
                    .change(
                      (s) => s.copyWith(hideReminderText: !s.hideReminderText),
                    ),
              ),
            ),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.people,
              title: text.whoCanSeeMyDay,
              onTap: () => context.push('/people/safe'),
            ),
            RowEntry(
              icon: AppIcon.warning,
              title: text.reportOrBlockSomeone,
              onTap: () => context.push('/people/safereport'),
            ),
          ]),
          NoteBox(
            icon: AppIcon.lock,
            text: text.daytwineNeverAsksForYourLocationIn,
          ),
        ],
      ),
    );
  }
}
