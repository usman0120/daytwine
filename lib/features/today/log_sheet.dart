import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Next { excuse, edit, history }

/// Log a routine (`log`): done, amounts, another time or an excuse (R5 to R7).
Future<void> showLogSheet(BuildContext context, TodayRow row) async {
  final next = await showAppSheet<_Next>(
    context,
    title: row.isJumuah ? AppText.of(context).jumuah : row.routine.title,
    builder: (context) => _LogSheet(row.key),
  );
  if (!context.mounted) return;
  switch (next) {
    case _Next.excuse:
      await _showExcuseSheet(context, row.key);
    case _Next.edit:
      unawaited(context.push('/today/edit?id=${row.key.routineId}'));
    case _Next.history:
      unawaited(context.push('/today/routine?id=${row.key.routineId}'));
    case null:
  }
}

class _LogSheet extends ConsumerStatefulWidget {
  const _LogSheet(this.slot);

  final DaySlot slot;

  @override
  ConsumerState<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<_LogSheet> {
  bool _notYet = false;

  TodayActions get _actions => ref.read(todayActionsProvider);

  Future<void> _then(Future<void> Function() save) async {
    await save();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickTime(TodayRow row) async {
    final start = _likelyMinutes(row);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
    );
    if (picked == null) return;
    final outcome = await _actions.doneAt(
      row,
      picked.hour * 60 + picked.minute,
    );
    if (!mounted) return;
    if (outcome == TimeOutcome.notYet) {
      setState(() => _notYet = true);
      return;
    }
    final text = AppText.of(context);
    showNotice(
      context,
      outcome == TimeOutcome.addedLater
          ? text.savedMarkedAsAddedLater
          : text.timeSaved,
    );
    Navigator.of(context).pop();
  }

  /// Where the picker starts: the saved time, now, or the planned time.
  int _likelyMinutes(TodayRow row) {
    final zone = ref.read(phoneZoneProvider);
    final day = row.key.day;
    final saved = row.result.doneAt;
    final time = row.time;
    return switch (saved) {
          final at?
              when dayAt(at, zone, dayEndsAt: ref.read(dayEndsAtProvider)) ==
                      day ||
                  row.routine.prayer != null =>
            minutesInto(day, at, zone),
          _ when _actions.isToday(row) => ref.read(minuteOfDayProvider),
          _ when time is ExactTime || time is PrayerTied => row.minutes,
          _ => 12 * 60,
        } %
        (24 * 60);
  }

  @override
  Widget build(BuildContext context) {
    final row = ref.watch(todayRowProvider(widget.slot));
    if (row == null) return const SizedBox.shrink();
    final text = AppText.of(context);
    final words = RowText.of(
      context,
      ref.watch(phoneZoneProvider),
      dayEndsAt: ref.watch(dayEndsAtProvider),
      now: ref.watch(nowProvider),
    );
    final excused = row.result.status == DayStatus.excused;
    final reason = ref.watch(_reasonProvider(widget.slot)).value;
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        if (words.sheetLine(row) case final line?) Text(line, style: quiet),
        switch (row.kind) {
          TrackingKind.count => _Amounts(row, words),
          TrackingKind.rating => ChipRow([
            for (var answer = 1; answer <= 5; answer++)
              (
                label: words.number(answer.toDouble()),
                selected: row.isDone && row.result.rating == answer,
                onTap: () => _then(() => _actions.rate(row, answer)),
              ),
          ]),
          _ => FilledWideButton(
            label: row.isDone
                ? text.markAsNotDone
                : _actions.isToday(row)
                ? text.doneNow
                : text.done2,
            onTap: () => _then(
              () => row.isDone
                  ? _actions.markNotDone(row)
                  : _actions.markDone(row),
            ),
          ),
        },
        // One more button is the small extra step (P3).
        if (row.routine.prayer != null &&
            !row.isDone &&
            ref.watch(prayerSettingsProvider).askCongregation)
          OutlineWideButton(
            label: text.inCongregation,
            onTap: () =>
                _then(() => _actions.markDone(row, inCongregation: true)),
          ),
        if (row.kind == TrackingKind.rating && row.isDone)
          OutlineWideButton(
            label: text.markAsNotDone,
            onTap: () => _then(() => _actions.markNotDone(row)),
          ),
        if (_notYet)
          Semantics(
            liveRegion: true,
            child: Text(text.thatTimeHasNotComeYet, style: quiet),
          ),
        RowGroup([
          // A rating has no time before it has an answer.
          if (row.kind != TrackingKind.rating || row.isDone)
            RowEntry(
              icon: AppIcon.clock,
              title: row.kind == TrackingKind.count
                  ? text.addAtAnotherTime
                  : text.doneAtAnotherTime,
              detail: row.kind == TrackingKind.count
                  ? text.twoDetails(
                      // The invisible marks keep the sign first in Urdu.
                      '\u2066${words.quickLabel(row)}\u2069',
                      text.chooseTheTime,
                    )
                  : text.chooseTheTime,
              onTap: () => _pickTime(row),
            ),
          if (row.routine.prayer != null)
            RowEntry(
              icon: AppIcon.lock,
              title: text.notRequired,
              detail: text.privateNeverShownToAnyone,
              onTap: () => _then(() async {
                await _actions.excuse(
                  row,
                  Reason(kind: ReasonKind.notRequired),
                );
                if (context.mounted) {
                  showNotice(context, text.markedNotRequired);
                }
              }),
            ),
          RowEntry(
            icon: AppIcon.edit,
            title: text.excuseIt,
            detail: excused && reason != null
                ? reasonText(text, reason)
                : text.itWillNotCountAsMissed,
            onTap: () => Navigator.of(context).pop(_Next.excuse),
          ),
          RowEntry(
            icon: AppIcon.chart,
            title: text.detailsAndHistory,
            onTap: () => Navigator.of(context).pop(_Next.history),
          ),
          RowEntry(
            icon: AppIcon.settings,
            title: text.edit,
            onTap: () => Navigator.of(context).pop(_Next.edit),
          ),
        ]),
      ],
    );
  }
}

/// Every quick amount, and one to take off again.
class _Amounts extends ConsumerWidget {
  const _Amounts(this.row, this.words);

  final TodayRow row;
  final RowText words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final actions = ref.watch(todayActionsProvider);
    final name = row.routine.title;
    final amounts = row.routine.quickAmounts;
    final least = amounts.reduce((a, b) => a < b ? a : b);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final amount in amounts)
          _AmountButton(
            label: '+${words.number(amount)}',
            meaning: text.addAmountTo(words.number(amount), name),
            strong: true,
            onTap: () => actions.addAmount(row, amount),
          ),
        _AmountButton(
          label: '\u2212${words.number(least)}',
          meaning: text.takeAmountOff(words.number(least), name),
          strong: false,
          onTap: row.result.amount > 0
              ? () => actions.takeOff(row, least)
              : null,
        ),
      ],
    );
  }
}

class _AmountButton extends StatelessWidget {
  const _AmountButton({
    required this.label,
    required this.meaning,
    required this.strong,
    required this.onTap,
  });

  final String label;
  final String meaning;
  final bool strong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: strong ? palette.primary : palette.surface,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: Sizes.touchMin,
              minHeight: Sizes.touchMin,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                // A sign stays before its number in every language.
                child: Text(
                  label,
                  textDirection: TextDirection.ltr,
                  semanticsLabel: meaning,
                  style: context.sizes.chip.copyWith(
                    color: strong
                        ? palette.onPrimary
                        : onTap == null
                        ? palette.quiet
                        : palette.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _reasonProvider = StreamProvider.autoDispose.family<Reason?, DaySlot>(
  (ref, slot) => ref.watch(dayLogProvider).watchReason(slot),
);

String reasonName(AppText text, ReasonKind kind) => switch (kind) {
  ReasonKind.busy => text.busy,
  ReasonKind.unwell => text.unwell,
  ReasonKind.travelling => text.travelling,
  ReasonKind.forgot => text.forgot,
  ReasonKind.resting => text.resting,
  ReasonKind.other => text.other,
  ReasonKind.notRequired => text.notRequired,
};

String reasonText(AppText text, Reason reason) => switch (reason.kind) {
  null => reason.words,
  final kind when reason.words.isEmpty => reasonName(text, kind),
  final kind => text.twoDetails(reasonName(text, kind), reason.words),
};

/// Write an excuse (`excuse`). Six reasons or a few words, all optional.
Future<void> _showExcuseSheet(BuildContext context, DaySlot slot) =>
    showAppSheet<void>(
      context,
      title: AppText.of(context).whyNotToday,
      builder: (context) => _ExcuseSheet(slot),
    );

class _ExcuseSheet extends ConsumerStatefulWidget {
  const _ExcuseSheet(this.slot);

  final DaySlot slot;

  @override
  ConsumerState<_ExcuseSheet> createState() => _ExcuseSheetState();
}

class _ExcuseSheetState extends ConsumerState<_ExcuseSheet> {
  final _words = TextEditingController();
  ReasonKind? _kind;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final saved = await ref.read(dayLogProvider).watchReason(widget.slot).first;
    if (!mounted || saved == null) return;
    setState(() {
      _kind = saved.kind;
      _words.text = saved.words;
    });
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _save(TodayRow row) async {
    setState(() => _saving = true);
    await ref
        .read(todayActionsProvider)
        .excuse(row, Reason(kind: _kind, words: _words.text));
    if (!mounted) return;
    showNotice(context, AppText.of(context).excusedYourStreakIsSafe);
    Navigator.of(context).pop();
  }

  Future<void> _remove(TodayRow row) async {
    setState(() => _saving = true);
    await ref.read(todayActionsProvider).removeExcuse(row);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final row = ref.watch(todayRowProvider(widget.slot));
    if (row == null) return const SizedBox.shrink();
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Text(
          text.aReasonIsOnlyForYouUnless,
          style: context.sizes.body.copyWith(color: context.palette.quiet),
        ),
        ChipRow([
          for (final kind in ReasonKind.values)
            // A prayer has its own row for that.
            if (kind != ReasonKind.notRequired)
              (
                label: reasonName(text, kind),
                selected: kind == _kind,
                // A second tap takes it away, since a reason is optional.
                onTap: () =>
                    setState(() => _kind = kind == _kind ? null : kind),
              ),
        ]),
        AppField(
          label: text.aFewWordsOptional,
          controller: _words,
          hint: text.guestsCameOver,
          maxLength: Reason.maxLength,
          onChanged: (_) {},
        ),
        FilledWideButton(
          label: text.save,
          onTap: _saving ? null : () => _save(row),
        ),
        if (row.result.status == DayStatus.excused)
          OutlineWideButton(
            label: text.removeTheExcuse,
            outlined: false,
            onTap: _saving ? null : () => _remove(row),
          ),
      ],
    );
  }
}
