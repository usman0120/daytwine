import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/routine/step_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Something with a due date, once or every year (`event`, R3).
class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({this.id, super.key});

  /// Null for a new one.
  final String? id;

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  final _name = TextEditingController();
  RoutineDraft? _draft;
  late Day _day = ref.read(todayProvider);
  bool _saving = false;
  bool _hasLogs = false;
  DraftReminder? _reminderBefore;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) {
      unawaited(_load(id));
    } else {
      final today = ref.read(todayProvider);
      _draft = RoutineDraft(start: today, repeat: Once(today), colour: 'gold');
    }
  }

  Future<void> _load(String id) async {
    final today = ref.read(todayProvider);
    final saved = await ref.read(routineStoreProvider).read(id, today: today);
    if (!mounted) return;
    setState(() {
      _draft = saved.draft;
      _reminderBefore = saved.draft.reminder;
      _hasLogs = saved.keepsKind;
      _name.text = saved.draft.name;
      _day = switch (saved.draft.repeat) {
        Once(:final day) => day,
        final rule => _next(rule, today),
      };
    });
  }

  /// The first day of [rule] that has not passed. 29 February takes up to
  /// eight years.
  static Day _next(RepeatRule rule, Day today) {
    for (var i = 0; i < 366 * 8; i++) {
      final day = today.addDays(i);
      if (rule.isDue(day, start: today)) return day;
    }
    return today;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _change(RoutineDraft next) => setState(() => _draft = next);

  void _setDay(Day day) => setState(() {
    _day = day;
    _draft = _draft!.copyWith(
      repeat: _draft!.repeat is Yearly ? Yearly(day.month, day.day) : Once(day),
    );
  });

  Future<void> _save() async {
    setState(() => _saving = true);
    final store = ref.read(routineStoreProvider);
    final today = ref.read(todayProvider);
    final draft = _draft!;
    if (widget.id case final id?) {
      await store.save(id, draft, today: today);
    } else {
      await store.add(draft);
    }
    if (!mounted) return;
    if (draft.reminder case final reminder? when reminder != _reminderBefore) {
      await askForReminders(context, ref, exact: true);
      if (!mounted) return;
    }
    final text = AppText.of(context);
    showNotice(context, text.savedFor(longDateText(text, _day)));
    context.pop();
  }

  Future<void> _remove() async {
    final text = AppText.of(context);
    final undo = await ref
        .read(routineStoreProvider)
        .archive(widget.id!, today: ref.read(todayProvider));
    if (!mounted) return;
    showNotice(
      context,
      text.archivedYourHistoryIsKept,
      action: (label: text.undo, onTap: () => unawaited(undo())),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final draft = _draft;
    return AppPage(
      title: widget.id == null ? text.taskOrDate : text.editTask,
      buttons: [
        FilledWideButton(
          label: text.save,
          onTap: (draft?.isComplete ?? false) && !_saving ? _save : null,
        ),
      ],
      child: draft == null ? const SizedBox.shrink() : _form(text, draft),
    );
  }

  Widget _form(AppText text, RoutineDraft draft) {
    final words = DraftWords.of(context);
    final today = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        AppField(
          label: text.whatIsIt,
          controller: _name,
          hint: text.paySchoolFees,
          maxLength: RoutineDraft.maxNameLength,
          onChanged: (typed) => _change(draft.copyWith(name: typed)),
        ),
        SegmentRow<bool>(
          choices: [(false, text.oneTime), (true, text.everyYear)],
          selected: draft.repeat is Yearly,
          onSelect: (yearly) => _change(
            draft.copyWith(
              repeat: yearly ? Yearly(_day.month, _day.day) : Once(_day),
            ),
          ),
        ),
        RowGroup([
          RowEntry(
            icon: AppIcon.calendar,
            title: text.date,
            detail: _day.year == today.year
                ? longDateText(text, _day)
                : dateText(text, _day),
            onTap: () async {
              final day = await pickDay(
                context,
                shown: _day < today ? today : _day,
                first: today,
              );
              if (day != null) _setDay(day);
            },
          ),
          RowEntry(
            icon: AppIcon.clock,
            title: text.time,
            detail: _timeText(text, words, draft),
            onTap: _openTime,
          ),
          RowEntry(
            icon: AppIcon.document,
            title: text.steps,
            detail: draft.writtenSteps.isEmpty
                ? text.noneYet
                : text.countSteps(draft.writtenSteps.length),
            // Past days need the way it was tracked.
            onTap: _hasLogs && draft.kind != TrackingKind.steps
                ? null
                : _openSteps,
          ),
          RowEntry(
            icon: AppIcon.bell,
            title: text.reminder,
            detail: _reminderText(text, words, draft.reminder),
            onTap: _openReminder,
          ),
        ]),
        if (widget.id != null)
          OutlineWideButton(
            label: text.deleteTask,
            outlined: false,
            onTap: _saving ? null : _remove,
          ),
      ],
    );
  }

  String _timeText(AppText text, DraftWords words, RoutineDraft draft) =>
      switch (draft.slots.first) {
        AnyTime() => text.anyTime,
        PartOfDay(part: DayPart.morning) => text.morning,
        PartOfDay(part: DayPart.noon) => text.noon,
        PartOfDay(part: DayPart.afternoon) => text.afternoon,
        PartOfDay(part: DayPart.evening) => text.evening,
        ExactTime(:final minutes) => words.clock(minutes),
        final PrayerTied time => words.times([time]),
      };

  static String _reminderText(
    AppText text,
    DraftWords words,
    DraftReminder? reminder,
  ) => switch (reminder) {
    DraftReminder(:final minutes?, daysBefore: > 0) => text.dayBeforeAt(
      words.clock(minutes),
    ),
    DraftReminder(:final minutes?) => text.onTheDayAt(words.clock(minutes)),
    _ => text.noReminderChoice,
  };

  Future<void> _openTime() => showAppSheet<void>(
    context,
    title: AppText.of(context).time,
    builder: (sheet) {
      final text = AppText.of(sheet);
      final words = DraftWords.of(sheet);
      final now = _draft!.slots.first;
      void choose(SlotTime time) {
        _change(_draft!.copyWith(slots: [time]));
        Navigator.of(sheet).pop();
      }

      return ChipRow([
        for (final (time, name) in <(SlotTime, String)>[
          (const AnyTime(), text.anyTime),
          (const PartOfDay(DayPart.morning), text.morning),
          (const PartOfDay(DayPart.noon), text.noon),
          (const PartOfDay(DayPart.afternoon), text.afternoon),
          (const PartOfDay(DayPart.evening), text.evening),
          if (now is ExactTime) (now, words.clock(now.minutes)),
        ])
          (label: name, selected: time == now, onTap: () => choose(time)),
        (
          label: text.chooseTheTime,
          selected: false,
          onTap: () async {
            final minutes = await pickTime(sheet, 10 * 60);
            if (minutes != null && sheet.mounted) choose(ExactTime(minutes));
          },
        ),
      ]);
    },
  );

  Future<void> _openSteps() => showAppSheet<void>(
    context,
    title: AppText.of(context).steps,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        StepList(
          steps: _draft!.steps,
          onChanged: (steps) {
            final has = steps.any((step) => step.title.trim().isNotEmpty);
            _change(
              _draft!
                  .withKind(
                    has || _hasLogs ? TrackingKind.steps : TrackingKind.tick,
                  )
                  .copyWith(steps: steps),
            );
          },
        ),
        FilledWideButton(
          label: AppText.of(sheet).ok,
          onTap: () => Navigator.of(sheet).pop(),
        ),
      ],
    ),
  );

  Future<void> _openReminder() => showAppSheet<void>(
    context,
    title: AppText.of(context).reminder,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, redraw) {
        final text = AppText.of(sheet);
        final words = DraftWords.of(sheet);
        final chosen = _draft!.reminder;
        final time = _draft!.slots.first;
        // A task for any time is best remembered in the morning.
        final minutes =
            chosen?.minutes ?? (time is AnyTime ? 9 * 60 : time.order);
        void choose(DraftReminder? next) {
          _change(_draft!.copyWith(reminder: () => next));
          redraw(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            RowGroup([
              RowEntry.check(
                title: text.noReminderChoice,
                isOn: chosen == null,
                onTap: () => choose(null),
              ),
              for (final (days, name) in [
                (0, text.onTheDay),
                (1, text.oneDayBefore),
              ])
                RowEntry.check(
                  title: name,
                  detail: words.clock(minutes),
                  isOn: chosen?.daysBefore == days,
                  onTap: () =>
                      choose(DraftReminder(minutes: minutes, daysBefore: days)),
                ),
            ]),
            if (chosen != null)
              OutlineWideButton(
                label: text.anotherTime,
                onTap: () async {
                  final picked = await pickTime(sheet, minutes);
                  if (picked == null) return;
                  choose(
                    DraftReminder(
                      minutes: picked,
                      daysBefore: chosen.daysBefore,
                    ),
                  );
                },
              ),
            FilledWideButton(
              label: text.ok,
              onTap: () => Navigator.of(sheet).pop(),
            ),
          ],
        );
      },
    ),
  );
}
