import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/data/backup.dart';
import 'package:daytwine/features/settings/password_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Gets everything back from the account or from a file (`restore`, H6).
class RestoreScreen extends ConsumerWidget {
  const RestoreScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final text = AppText.of(context);
    Uint8List? file;
    try {
      file = await ref.read(phoneProvider).openFile();
    } on PlatformException {
      if (context.mounted) showNotice(context, text.couldNotOpenFile);
      return;
    }
    final bytes = file;
    if (bytes == null || !context.mounted) return;
    final hasOwn = await ref.read(routineStoreProvider).hasAny();
    if (!context.mounted) return;
    final done = await showPasswordSheet(
      context,
      title: text.openTheBackup,
      hint: text.password,
      explanation: hasOwn ? text.replacesThisPhone : text.passwordOfTheFile,
      button: text.restore,
      isNew: false,
      onPassword: (password) async {
        try {
          await ref.read(backupProvider).restore(bytes, password);
          await ref
              .read(settingsStoreProvider)
              .change((s) => s.copyWith(started: true));
          return null;
        } on BackupException catch (error) {
          return switch (error.problem) {
            BackupProblem.wrongPassword => text.wrongBackupPassword,
            BackupProblem.notABackup => text.notABackupFile,
            BackupProblem.tooNew => text.backupTooNew,
          };
        }
      },
    );
    if (!done || !context.mounted) return;
    showNotice(context, text.backupRestored);
    context.go('/today');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    return AppPage(
      title: text.restore,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry(
              icon: AppIcon.person,
              title: text.signInAndRestore,
              detail: text.getYourSyncedRoutinesBack,
              onTap: () => context.push('/start/signin?again=1'),
            ),
            RowEntry(
              icon: AppIcon.download,
              title: text.openABackupFile,
              detail: text.savedEarlierFromSettings,
              onTap: () => unawaited(_open(context, ref)),
            ),
          ]),
          NoteBox(
            icon: AppIcon.lock,
            text: text.aBackupFileNeedsThePasswordYou,
          ),
        ],
      ),
    );
  }
}
