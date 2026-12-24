import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:material_ui/material_ui.dart';

/// Such as "a reminder at 8 PM".
String reminderText(BuildContext context, RoutineDraft draft) {
  final text = AppText.of(context);
  return switch (draft.reminder) {
    null => text.noReminder,
    (minutes: null, isImportant: _) => text.aReminderEachTime,
    (minutes: final minutes?, isImportant: _) => text.aReminderAt(
      DraftWords.of(context).clock(minutes),
    ),
  };
}

/// Chooses the reminder of a routine (R13). There is none until it is picked.
Future<void> showReminderSheet(
  BuildContext context, {
  required RoutineDraft draft,
  required ValueChanged<DraftReminder?> onChanged,
}) {
  var chosen = draft.reminder;
  return showAppSheet<void>(
    context,
    title: AppText.of(context).reminder,
    builder: (context) => StatefulBuilder(
      builder: (context, redraw) {
        final text = AppText.of(context);
        final usual = draft.usualReminderMinutes;
        final now = chosen;
        void choose(DraftReminder? next) {
          redraw(() => chosen = next);
          onChanged(next);
        }

        Future<void> pick() async {
          final minutes = await pickTime(context, now?.minutes ?? usual!);
          if (minutes == null || !context.mounted) return;
          choose((minutes: minutes, isImportant: chosen?.isImportant ?? false));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            RowGroup([
              RowEntry.check(
                title: text.noReminderChoice,
                isOn: now == null,
                onTap: () => choose(null),
              ),
              RowEntry.check(
                title: usual == null
                    ? text.eachTime
                    : text.reminderAtTime(
                        DraftWords.of(context).clock(now?.minutes ?? usual),
                      ),
                isOn: now != null,
                onTap: () =>
                    choose(now ?? (minutes: usual, isImportant: false)),
              ),
            ]),
            if (now != null && usual != null)
              OutlineWideButton(label: text.anotherTime, onTap: pick),
            if (now != null)
              RowGroup([
                RowEntry.toggle(
                  icon: AppIcon.moon,
                  title: text.soundInQuietHours,
                  isOn: now.isImportant,
                  onTap: () => choose((
                    minutes: now.minutes,
                    isImportant: !now.isImportant,
                  )),
                ),
              ]),
            FilledWideButton(
              label: text.ok,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    ),
  );
}
