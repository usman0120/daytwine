import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A new goal, or a change to [goal] (`goal`, R12).
Future<void> showGoalSheet(BuildContext context, {GoalOfRoutine? goal}) {
  final text = AppText.of(context);
  return showAppSheet<void>(
    context,
    title: goal == null ? text.newGoal : text.editGoal,
    builder: (_) => _GoalSheet(goal),
  );
}

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet(this.goal);

  final GoalOfRoutine? goal;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  static const double _most = 1000000;

  late final TextEditingController _amount = TextEditingController(
    text: switch (widget.goal) {
      null => '',
      final goal => _plain(_shown(goal)),
    },
  );
  late String? _routine = widget.goal?.routine.id;

  /// Null keeps the dates of the goal that is edited.
  late GoalPeriod? _period = widget.goal == null ? GoalPeriod.month : null;

  /// A timer saves minutes, and people think in hours.
  static double _shown(GoalOfRoutine goal) {
    final amount = goal.progress.goal.amount;
    return goal.routine.judge.schedule.kind == TrackingKind.timer
        ? amount / 60
        : amount;
  }

  static String _plain(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// What was typed, or null while it cannot be saved.
  double? _typed(TrackingKind kind) {
    final number = double.tryParse(_amount.text.replaceAll(',', ''));
    if (number == null || number <= 0 || number > _most) return null;
    if (kind == TrackingKind.timer) return number * 60;
    // Days are whole.
    return goalAddsAmounts(kind) || number == number.roundToDouble()
        ? number
        : null;
  }

  Future<void> _save(RoutineDays routine, double amount) async {
    final before = widget.goal?.progress.goal;
    final days = switch (_period) {
      null => (from: before!.from, to: before.to),
      final period => daysOfPeriod(period, ref.read(todayProvider)),
    };
    await ref
        .read(goalStoreProvider)
        .save(
          id: before?.id,
          routineId: routine.id,
          amount: amount,
          from: days.from,
          to: days.to,
        );
    if (!mounted) return;
    showNotice(context, AppText.of(context).goalSaved);
    Navigator.of(context).pop();
  }

  Future<void> _delete(String id) async {
    await ref.read(goalStoreProvider).delete(id);
    if (!mounted) return;
    showNotice(context, AppText.of(context).goalDeleted);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final active = [
      for (final routine
          in ref.watch(todayRoutinesProvider).value ?? const <RoutineDays>[])
        if (!routine.isArchived) routine,
    ];
    final goal = widget.goal;
    final routine =
        active.where((r) => r.id == _routine).firstOrNull ??
        goal?.routine ??
        active.firstOrNull;
    if (routine == null) return Text(text.addARoutineFirst);
    final kind = routine.judge.schedule.kind;
    final (unit, example) = switch ((kind, routine.unit)) {
      (TrackingKind.timer, _) => (text.unitHours, 20),
      (TrackingKind.count, null || '') => ('', 100),
      (TrackingKind.count, final unit?) => (unitName(text, unit), 300),
      _ => (text.unitDays, 25),
    };
    final amount = _typed(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        AppField(
          label: unit.isEmpty
              ? text.iWantToReach
              : text.labelWithUnit(text.iWantToReach, unit),
          controller: _amount,
          onChanged: (_) => setState(() {}),
          maxLength: 9,
          numeric: true,
          hint: unit.isEmpty
              ? '$example'
              : text.amountWithUnit('$example', unit),
        ),
        // The unit belongs to the routine, so a saved goal keeps it.
        if (goal == null)
          ChipRow([
            for (final choice in active)
              (
                label: choice.title,
                selected: choice.id == routine.id,
                onTap: () => setState(() => _routine = choice.id),
              ),
          ]),
        SegmentRow<GoalPeriod?>(
          choices: [
            (GoalPeriod.month, text.thisMonth),
            (GoalPeriod.threeMonths, text.countMonths(3)),
            (GoalPeriod.year, text.thisYear),
          ],
          selected: _period,
          onSelect: (period) => setState(() => _period = period),
        ),
        FilledWideButton(
          label: text.save,
          onTap: amount == null ? null : () => _save(routine, amount),
        ),
        if (goal != null)
          OutlineWideButton(
            label: text.deleteGoal,
            outlined: false,
            onTap: () => _delete(goal.progress.goal.id),
          ),
      ],
    );
  }
}
