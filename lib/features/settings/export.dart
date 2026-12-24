import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/csv_export.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool _busy = false;

/// Makes a file, asks where to keep it and says how it went.
Future<void> saveToPhone(
  BuildContext context,
  WidgetRef ref,
  String name,
  String type,
  String saved,
  Future<Uint8List> Function() make,
) async {
  if (_busy) return;
  _busy = true;
  final text = AppText.of(context);
  final phone = ref.read(phoneProvider);
  String? message;
  try {
    if (await phone.saveFile(name, type, await make())) message = saved;
  } on PlatformException {
    message = text.couldNotSaveFile;
  } finally {
    _busy = false;
  }
  if (message != null && context.mounted) showNotice(context, message);
}

/// Everything as a table that other programs open (H6).
Future<void> exportTable(BuildContext context, WidgetRef ref) {
  final text = AppText.of(context);
  final today = ref.read(todayProvider);
  final (db, zone) = (ref.read(databaseProvider), ref.read(phoneZoneProvider));
  return saveToPhone(
    context,
    ref,
    'daytwine-$today.csv',
    'text/csv',
    text.exportSavedToYourPhone,
    () => exportCsv(
      db,
      today: today,
      zone: zone,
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
