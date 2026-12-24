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
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/csv_export.dart';
import 'package:daytwine/domain/day_judge.dart';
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
  bool _busy = false;

  /// Makes a file, asks where to keep it and says how it went.
  Future<void> _save(
    String name,
    String type,
    String saved,
    Future<Uint8List> Function() make,
  ) async {
    if (_busy) return;
    _busy = true;
    final text = AppText.of(context);
    String? message;
    try {
      final bytes = await make();
      if (await ref.read(phoneProvider).saveFile(name, type, bytes)) {
        message = saved;
      }
    } on PlatformException {
      message = text.couldNotSaveFile;
    } finally {
      _busy = false;
    }
    if (message != null && mounted) showNotice(context, message);
  }

  Future<void> _export() {
    final text = AppText.of(context);
    final today = ref.read(todayProvider);
    return _save(
      'daytwine-$today.csv',
      'text/csv',
      text.exportSavedToYourPhone,
      () => exportCsv(
        ref.read(databaseProvider),
        today: today,
        zone: ref.read(phoneZoneProvider),
        words: (
          heads: [
            text.date,
            text.routine,
            text.csvResult,
            text.csvAmount,
            text.target,
            text.unitLabel,
            text.time,
            text.csvNote,
          ],
          status: (status) => switch (status) {
            DayStatus.done => text.done3,
            DayStatus.partlyDone => text.partlyDone,
            DayStatus.missed => text.missed2,
            DayStatus.open => text.open,
            DayStatus.skipped => text.statusSkipped,
            DayStatus.excused => text.excused2,
            DayStatus.paused => text.paused,
            DayStatus.notDue || DayStatus.free || DayStatus.unknown => '',
          },
          unit: (unit) => unitName(text, unit),
          later: text.addedLater,
        ),
      ),
    );
  }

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
    await _save(
      'daytwine-${ref.read(todayProvider)}.backup',
      'application/octet-stream',
      text.backupSavedToYourPhone,
      () async => bytes,
    );
  }

  Future<void> _clear() async {
    final text = AppText.of(context);
    final sure = await showAppSheet<bool>(
      context,
      title: text.clearThisPhone2,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Text(
            text.clearGuest,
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
    await ref.read(backupProvider).clear();
    router.go('/start/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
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
              detail: text.youUseItAsAGuest,
              isOn: false,
            ),
          ]),
          SectionTitle(text.yourCopy),
          RowGroup([
            RowEntry(
              icon: AppIcon.document,
              title: text.exportAsATable,
              detail: text.csvOpensInExcelOrSheets,
              onTap: () => unawaited(_export()),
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
              detail: text.clearGuestDetail,
              danger: true,
              onTap: () => unawaited(_clear()),
            ),
          ]),
        ],
      ),
    );
  }
}
