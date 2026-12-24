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
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/features/settings/account_rows.dart';
import 'package:daytwine/features/settings/export.dart';
import 'package:daytwine/features/settings/password_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Export, backup file and clearing the phone (`datas`, H6).
class DataScreen extends ConsumerStatefulWidget {
  const DataScreen({super.key});

  @override
  ConsumerState<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends ConsumerState<DataScreen> {
  bool _isSyncing = false;

  Future<void> _backup() async {
    final text = AppText.of(context);
    Uint8List? file;
    final done = await showPasswordSheet(
      context,
      title: text.saveABackup,
      hint: text.atLeast10Characters,
      explanation: text.withoutThisPasswordNobodyCanOpenThe,
      button: text.saveTheFile,
      isNew: true,
      onPassword: (password) async {
        file = await ref.read(backupProvider).make(password);
        return null;
      },
    );
    final bytes = file;
    if (!done || bytes == null || !mounted) return;
    await saveToPhone(
      context,
      ref,
      'daytwine-${ref.read(todayProvider)}.backup',
      'application/octet-stream',
      text.backupSavedToYourPhone,
      () async => bytes,
    );
  }

  Future<void> _sync() async {
    final text = AppText.of(context);
    setState(() => _isSyncing = true);
    final outcome = await ref.read(syncProvider).run(force: true);
    if (!mounted) return;
    setState(() => _isSyncing = false);
    final refused = (await ref.read(syncStateProvider.future)).refused;
    if (!mounted) return;
    showNotice(context, switch (outcome) {
      SyncOutcome.done when refused > 0 => text.changesRefused(refused),
      SyncOutcome.done || SyncOutcome.off => text.upToDate,
      SyncOutcome.offline => text.noConnectionTryLater,
      SyncOutcome.signedOut => text.signInAgain,
    });
  }

  Future<void> _clear({required bool isGuest}) async {
    final text = AppText.of(context);
    final work = ref.read(accountWorkProvider);
    var warning = text.clearGuest;
    if (!isGuest) {
      setState(() => _isSyncing = true);
      await work.sendLast();
      final isUnsent = await work.hasUnsent();
      if (!mounted) return;
      setState(() => _isSyncing = false);
      warning = [
        text.yourAccountAndSyncedDataStaySafe,
        if (isUnsent) text.unsentChanges,
      ].join('\n\n');
    }
    final sure = await showAppSheet<bool>(
      context,
      title: text.clearThisPhone2,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Text(
            warning,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          FilledWideButton(
            label: text.clearThisPhone,
            danger: true,
            onTap: () => Navigator.of(context).pop(true),
          ),
          OutlineWideButton(
            label: text.cancel,
            outlined: false,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final router = GoRouter.of(context);
    showNotice(context, text.thisPhoneIsCleared);
    final backup = ref.read(backupProvider);
    if (!isGuest) await work.leave();
    await backup.clear();
    router.go('/start/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final account = ref.watch(accountProvider).value;
    final isGuest = account == null;
    return AppPage(
      title: text.dataAndBackup,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.download,
              title: text.syncAndBackup,
              detail: isGuest
                  ? text.youUseItAsAGuest
                  : lastSyncText(text, ref, account),
              isOn: account?.isSyncOn ?? false,
              onTap: isGuest
                  ? () => context.push('/start/signin')
                  : () => unawaited(
                      ref
                          .read(accountWorkProvider)
                          .setSync(isOn: !account.isSyncOn),
                    ),
            ),
            if (account?.isSyncOn ?? false)
              RowEntry(
                icon: AppIcon.send,
                title: text.syncNow,
                detail: _isSyncing ? text.syncing : waitingText(text, ref),
                onTap: _isSyncing ? null : () => unawaited(_sync()),
              ),
          ]),
          SectionTitle(text.yourCopy),
          RowGroup([
            RowEntry(
              icon: AppIcon.document,
              title: text.exportAsATable,
              detail: text.csvOpensInExcelOrSheets,
              onTap: () => unawaited(exportTable(context, ref)),
            ),
            RowEntry(
              icon: AppIcon.lock,
              title: text.saveABackupFile,
              detail: text.protectedWithAPassword,
              onTap: () => unawaited(_backup()),
            ),
            RowEntry(
              icon: AppIcon.download,
              title: text.restoreABackup,
              onTap: () => context.push('/start/restore'),
            ),
          ]),
          SectionTitle(text.delete),
          RowGroup([
            RowEntry(
              icon: AppIcon.archive,
              title: text.clearThisPhone,
              detail: isGuest
                  ? text.clearGuestDetail
                  : text.syncedDataStaysInYourAccount,
              danger: true,
              onTap: _isSyncing
                  ? null
                  : () => unawaited(_clear(isGuest: isGuest)),
            ),
            if (!isGuest)
              RowEntry(
                icon: AppIcon.archive,
                title: text.deleteAccount,
                detail: text.removesYourAccountAndSyncedData,
                danger: true,
                onTap: () => context.push('/settings/del1'),
              ),
          ]),
        ],
      ),
    );
  }
}
