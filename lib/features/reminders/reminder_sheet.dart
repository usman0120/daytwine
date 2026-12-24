import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/reminder_plan.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:material_ui/material_ui.dart';

/// Such as "a reminder at 8 PM".
String reminderText(BuildContext context, RoutineDraft draft) {
  final text = AppText.of(context);
  return switch (draft.reminder) {
    null => text.noReminder,
    DraftReminder(every: _?) => text.aReminderEveryTwoHours,
    DraftReminder(:final minutes?) when _tiedTo(draft) != null =>
      switch (minutes - _tiedTo(draft)!.order) {
        0 => text.aReminderWhenItStarts,
        final by when by > 0 => text.aReminderAfter(by),
        final by => text.aReminderBefore(-by),
      },
    DraftReminder(:final minutes?) => text.aReminderAt(
      DraftWords.of(context).clock(minutes),
    ),
    _ => text.aReminderEachTime,
  };
}

/// The time that moves with a prayer, when it is the only one.
PrayerTied? _tiedTo(RoutineDraft draft) => switch (draft.timesInOrder) {
  [final PrayerTied time] => time,
  _ => null,
};

/// Chooses the reminder of a routine (R13). There is none until it is picked.
Future<void> showReminderSheet(
  BuildContext context, {
  required RoutineDraft draft,
  required ValueChanged<DraftReminder?> onChanged,
}) => showAppSheet<void>(
  context,
  title: AppText.of(context).reminder,
  builder: (_) => _ReminderSheet(draft, onChanged),
);

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet(this.draft, this.onChanged);

  final RoutineDraft draft;
  final ValueChanged<DraftReminder?> onChanged;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late DraftReminder? _chosen = widget.draft.reminder;

  void _choose(DraftReminder? next) {
    setState(() => _chosen = next);
    widget.onChanged(next);
  }

  Future<void> _pick(int shown) async {
    final minutes = await pickTime(context, shown);
    if (minutes == null || !mounted) return;
    _choose(
      DraftReminder(
        minutes: minutes,
        isImportant: _chosen?.isImportant ?? false,
        every: _chosen?.every,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final clock = DraftWords.of(context).clock;
    final usual = widget.draft.usualReminderMinutes;
    final tied = _tiedTo(widget.draft);
    final chosen = _chosen;
    final once = chosen?.every == null ? chosen : null;
    final again = chosen?.every == null ? null : chosen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        RowGroup([
          RowEntry.check(
            title: text.noReminderChoice,
            isOn: chosen == null,
            onTap: () => _choose(null),
          ),
          RowEntry.check(
            title: usual == null
                ? text.eachTime
                : tied != null
                ? text.whenItStarts
                : text.reminderAtTime(clock(once?.minutes ?? usual)),
            isOn: once != null,
            onTap: () => _choose(once ?? DraftReminder(minutes: usual)),
          ),
          if (widget.draft.kind == TrackingKind.count && usual != null)
            RowEntry.check(
              title: text.everyTwoHours,
              detail: text.timeRange(
                clock((again ?? DraftReminder.twoHourly).minutes!),
                clock(ReminderRule.lastRepeat),
              ),
              isOn: again != null,
              onTap: () => _choose(again ?? DraftReminder.twoHourly),
            ),
        ]),
        // The time itself moves daily, so only the distance can be chosen.
        if (chosen != null && tied != null)
          ChipRow([
            for (final by in const [-15, -10, 0, 10, 20])
              (
                label: switch (by) {
                  0 => text.whenItStarts,
                  > 0 => text.minutesAfter(by),
                  _ => text.minutesBefore(-by),
                },
                selected: chosen.minutes == tied.order + by,
                onTap: () => _choose(
                  DraftReminder(
                    minutes: tied.order + by,
                    isImportant: chosen.isImportant,
                  ),
                ),
              ),
          ])
        else if (chosen != null && usual != null)
          OutlineWideButton(
            label: text.anotherTime,
            onTap: () => _pick(chosen.minutes ?? usual),
          ),
        if (chosen != null)
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.moon,
              title: text.soundInQuietHours,
              isOn: chosen.isImportant,
              onTap: () => _choose(
                DraftReminder(
                  minutes: chosen.minutes,
                  isImportant: !chosen.isImportant,
                  every: chosen.every,
                ),
              ),
            ),
          ]),
        FilledWideButton(
          label: text.ok,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
