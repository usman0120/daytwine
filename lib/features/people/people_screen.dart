import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/database/app_database.dart' show RoutineRow;
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/features/child/child_day.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What others suggested and what was not answered yet (S3).
final suggestedProvider = StreamProvider<List<RoutineRow>>(
  (ref) => ref.watch(routineStoreProvider).watchSuggested(),
);

/// The third tab: everyone under their own sky (`people`).
class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final plans = ref.watch(plansProvider).value;
    final suggested = ref.watch(suggestedProvider).value ?? const [];
    final helped = [
      ...?plans?.helped.where((p) => !p.isWaiting),
      ...?plans?.helped.where((p) => p.isWaiting),
    ];
    // A plan stays after its last reader left, because its routines are mine.
    final mine = [
      ...?plans?.ofMine.where((p) => p.helpers.isNotEmpty || p.invite != null),
    ];
    void open(String page) => unawaited(context.push(page));
    return TabPage(
      title: text.people,
      subtitle: text.everyoneUnderTheirOwnSky,
      actions: [
        (
          icon: AppIcon.heart,
          label: text.dailyUpdates,
          onTap: () => open('/updates/cards'),
        ),
        (
          icon: AppIcon.link,
          label: text.enterACode,
          onTap: () => open('/people/code'),
        ),
      ],
      children: [
        if (suggested.isNotEmpty) ...[
          SectionTitle(text.suggestedForYou),
          RowGroup([
            for (final routine in suggested)
              RowEntry(
                dot: fillOf(routine.colour),
                title: routine.title,
                detail: text.nameSuggested(
                  nameOf(mine, routine.spaceId, routine.createdBy),
                ),
                onTap: () => open('/people/suggested?id=${routine.id}'),
              ),
          ]),
        ],
        if (helped.isNotEmpty) ...[
          SectionTitle(text.peopleIHelp),
          for (final plan in helped)
            if (plan.isWaiting)
              RowGroup([
                RowEntry(
                  icon: AppIcon.person,
                  title: plan.name,
                  detail: text.waitingForAnAnswer,
                  onTap: () => open('/people/planpending?id=${plan.id}'),
                ),
              ])
            else
              _PersonCard(plan, key: ValueKey(plan.id)),
        ],
        if (mine.isNotEmpty) ...[
          SectionTitle(text.peopleWhoCareForMe),
          RowGroup([
            for (final plan in mine) ...[
              for (final helper in plan.helpers)
                RowEntry(
                  icon: AppIcon.heart,
                  title: helper.name,
                  detail: plan.isPaused
                      ? text.sharingPaused
                      : _whatTheySee(text, ref, plan),
                  onTap: () => open('/people/safe'),
                ),
              if (plan.helpers.isEmpty && plan.invite != null)
                RowEntry(
                  icon: AppIcon.heart,
                  title: plan.name,
                  detail: text.waitingForAnAnswer,
                  onTap: () => open('/people/planpending?id=${plan.id}'),
                ),
            ],
          ]),
        ],
        if (plans != null && helped.isEmpty && mine.isEmpty) ...[
          BigSentence(text.nobodyHereYet),
          Quiet(text.nobodyHereYetWhy),
        ],
        if (plans != null) ...[
          OutlineWideButton(
            label: text.makeAPlanForSomeone,
            onTap: () => open('/people/planwho'),
          ),
          OutlineWideButton(
            label: text.letSomeoneSeeMyDay,
            onTap: () => open('/people/share'),
          ),
        ],
      ],
    );
  }

  static String _whatTheySee(AppText text, WidgetRef ref, Plan plan) {
    final today = ref.watch(todayProvider);
    final routines = ref
        .watch(
          planRoutinesProvider((
            space: plan.id,
            from: today,
            to: today,
            today: today,
          )),
        )
        .value;
    final names = [
      for (final routine in routines ?? const <RoutineDays>[])
        if (!routine.isArchived) routine.title,
    ];
    return names.isEmpty ? text.getsMyDailyUpdate : names.join(text.listComma);
  }
}

/// Someone's sky, their day and when it last arrived (S5).
class _PersonCard extends ConsumerWidget {
  const _PersonCard(this.plan, {super.key});

  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final clock = ref.watch(theirClockProvider(plan.id));
    final routines = ref
        .watch(
          planRoutinesProvider((
            space: plan.id,
            from: clock.today,
            to: clock.today,
            today: clock.today,
          )),
        )
        .value;
    final rows = rowsOn(clock.today, routines ?? const []);
    final count = countOf(rows);
    final sky = skyAt(clock.minute);
    final ink = SkyColours.values.byName(sky.phase.name).ink;
    final zone = plan.zone;
    final time = clockText(
      MaterialLocalizations.of(context),
      clock.minute,
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final arrived = plan.syncedAt;
    final child = plan.isChild ? ref.watch(childDayProvider(plan.id)) : null;
    String number(int value) => numberText(text, value.toDouble());
    final said = child != null && child.steps.isNotEmpty
        ? [
            text.nOfTotal(child.done, child.steps.length),
            if (child.waiting > 0) text.nToConfirm(number(child.waiting)),
          ].join(text.listComma)
        : plan.isPaused
        ? text.sharingPaused
        : rows.isEmpty
        ? text.nothingPlanned
        : text.ofDone(count.done, count.total);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => context.push(
            '/people/${plan.isChild ? 'childhome' : 'person'}?id=${plan.id}',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(
                painter: SmallSkyPainter(
                  sky,
                  flip: Directionality.of(context) == TextDirection.rtl,
                  radius: 15,
                  hasTwoHills: false,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 96),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 9, 16, 34),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sizes.section.copyWith(
                            fontSize: 19,
                            color: ink,
                          ),
                        ),
                        Text(
                          zone == null
                              ? plan.isChild
                                    ? text.placeAndTime(text.onThisPhone, time)
                                    : time
                              : text.placeAndTime(
                                  placeOfZone(ref, text, zone),
                                  time,
                                ),
                          style: sizes.detail.copyWith(color: ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (rows.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: ExcludeSemantics(
                    child: DayBar(
                      height: 8,
                      label: said,
                      parts: [
                        if (child != null)
                          for (final step in child.steps)
                            (
                              colour: colourOf(step.row.routine),
                              fill: step.isDone ? 1 : 0,
                            )
                        else
                          for (final row in rows)
                            if (!row.result.status.isNeutral)
                              (colour: colourOf(row.routine), fill: row.fill),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      said,
                      style: sizes.button.copyWith(
                        fontWeight: FontWeight.w500,
                        fontVariations: const [FontVariation.weight(500)],
                        color: palette.text,
                      ),
                    ),
                    Text(
                      plan.isChild && plan.zone == null
                          ? text.here
                          : arrived == null
                          ? text.nothingArrivedYet
                          : agoText(
                              text,
                              ref.watch(nowProvider).difference(arrived),
                            ),
                      style: sizes.detail.copyWith(color: palette.quiet),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
