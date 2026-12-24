import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/progress_card.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:daytwine/features/history/summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Totals that were reached (`milestones`, J3). None is ever taken away.
class MilestonesScreen extends ConsumerStatefulWidget {
  const MilestonesScreen({super.key});

  @override
  ConsumerState<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends ConsumerState<MilestonesScreen> {
  late final MilestoneStore _store;

  @override
  void initState() {
    super.initState();
    // It cannot be looked up any more when the page closes.
    _store = ref.read(milestoneStoreProvider);
  }

  @override
  void dispose() {
    // They were new until now.
    unawaited(_store.markSeen());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final reached = ref.watch(milestonesProvider).value;
    final next =
        ref.watch(nextMilestonesProvider).value ?? const <NextMilestone>[];
    final names = ref.watch(routineNamesProvider).value ?? const {};
    final today = ref.watch(todayProvider);
    return AppPage(
      title: text.milestones,
      subtitle: text.theyStayYoursEvenAfterABreak,
      child: reached == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                if (reached.isEmpty)
                  Text(
                    text.noMilestonesYet,
                    style: context.sizes.body.copyWith(
                      color: context.palette.quiet,
                    ),
                  )
                else
                  RowGroup([
                    for (final (:milestone, :on, :isNew) in reached)
                      RowEntry(
                        icon: _icon(milestone.kind),
                        title: milestoneTitle(text, milestone, names),
                        detail: milestone.kind == MilestoneKind.backAgain
                            ? text.returnedAfterAWeekAway
                            : dateText(
                                text,
                                on,
                                withYear: today.daysSince(on) > 330,
                              ),
                        value: isNew ? text.newOnes : null,
                        isInfo: true,
                      ),
                  ]),
                if (next.isNotEmpty) ...[
                  SectionTitle(text.next),
                  for (final (:milestone, :have) in next.take(3))
                    ProgressCard(
                      title: milestoneTitle(text, milestone, names),
                      value: _soFar(text, milestone, have),
                      detail: milestone.kind == MilestoneKind.days
                          ? text.anyDayWithAtLeastOneRoutine
                          : text.addsUpByItself,
                      part: have / milestone.amount,
                      colour: switch (milestone.kind) {
                        MilestoneKind.prayers => RoutineColour.indigo.fill,
                        MilestoneKind.hours => RoutineColour.plum.fill,
                        MilestoneKind.together => RoutineColour.rose.fill,
                        MilestoneKind.updates => RoutineColour.sky.fill,
                        _ => RoutineColour.gold.fill,
                      },
                    ),
                ],
              ],
            ),
    );
  }

  static AppIcon _icon(MilestoneKind kind) => switch (kind) {
    MilestoneKind.fullDay || MilestoneKind.days => AppIcon.star,
    MilestoneKind.backAgain => AppIcon.heart,
    MilestoneKind.prayers => AppIcon.moon,
    MilestoneKind.hours => AppIcon.clock,
    MilestoneKind.updates => AppIcon.send,
    MilestoneKind.together => AppIcon.people,
  };

  static String _soFar(AppText text, Milestone milestone, int have) {
    final amount = milestone.amount;
    return switch (milestone.kind) {
      MilestoneKind.prayers => text.ofPrayers(have, amount),
      MilestoneKind.hours => text.ofHours('$have', '$amount'),
      MilestoneKind.updates => text.ofUpdates(have, amount),
      _ => text.ofDays('$have', '$amount'),
    };
  }
}
