import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/progress_card.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/features/history/goal_sheet.dart';
import 'package:daytwine/features/history/goal_text.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// The generated type is long and says nothing new.
// ignore: specify_nonobvious_property_types
final goalsProvider = StreamProvider.autoDispose<List<GoalOfRoutine>>(
  (ref) => ref.watch(goalStoreProvider).watch(ref.watch(todayProvider)),
);

/// Totals to reach over a period (`goals`, R12).
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final goals = ref.watch(goalsProvider).value;
    final open = [
      for (final goal in goals ?? const <GoalOfRoutine>[])
        // An archived routine cannot add to its goal any more.
        if (goal.progress.state == GoalState.open && !goal.routine.isArchived)
          goal,
    ];
    final finished = [
      for (final goal in (goals ?? const <GoalOfRoutine>[]).reversed)
        if (goal.progress.state != GoalState.open) goal,
    ];
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);

    Widget card(GoalOfRoutine goal) {
      final words = GoalText(text, goal);
      return ProgressCard(
        title: words.title,
        value: words.soFar,
        detail: words.line,
        part: goal.progress.part,
        colour: colourOf(goal.routine).fill,
        onTap: () => unawaited(showGoalSheet(context, goal: goal)),
      );
    }

    void add() => unawaited(showGoalSheet(context));
    return AppPage(
      title: text.goals,
      actions: [(icon: AppIcon.edit, label: text.newGoal, onTap: add)],
      buttons: [FilledWideButton(label: text.newGoal, onTap: add)],
      child: goals == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                if (goals.isEmpty) Text(text.noGoalsYet, style: quiet),
                ...open.map(card),
                if (finished.isNotEmpty) ...[
                  SectionTitle(text.finished),
                  ...finished.map(card),
                ],
                Text(text.goalsAddUpByThemselvesFromWhat, style: quiet),
              ],
            ),
    );
  }
}
