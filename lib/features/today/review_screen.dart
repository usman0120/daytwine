import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/emoji_row.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:daytwine/features/updates/my_update_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How a day was, from hard to great.
List<(String, String)> moods(AppText text) => [
  ('\u{1F61E}', text.hardDay),
  ('\u{1F615}', text.notGreat),
  ('\u{1F610}', text.okay),
  ('\u{1F642}', text.good),
  ('\u{1F604}', text.great),
];

/// Open routines, reasons, a mood and a note (`review`, U1). Every part is
/// optional.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({this.day, super.key});

  /// An earlier day, to correct its update. Null is today.
  final Day? day;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// It stays the same day when midnight passes meanwhile.
  late final Day _day = widget.day ?? ref.read(todayProvider);
  final _note = TextEditingController();
  final _kinds = <DaySlot, ReasonKind?>{};
  final _words = <DaySlot, TextEditingController>{};
  int? _mood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final saved = await ref.read(dayNoteStoreProvider).read(_day);
    if (!mounted) return;
    setState(() {
      _mood = saved.mood;
      _note.text = saved.note;
      for (final MapEntry(key: (id, slot), value: reason)
          in saved.reasons.entries) {
        final key = (routineId: id, day: _day, slot: slot);
        _kinds[key] = reason.kind;
        _wordsOf(key).text = reason.words;
      }
    });
  }

  TextEditingController _wordsOf(DaySlot key) =>
      _words[key] ??= TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    for (final words in _words.values) {
      words.dispose();
    }
    super.dispose();
  }

  Future<void> _save(List<TodayRow> open) async {
    setState(() => _saving = true);
    await ref
        .read(dayNoteStoreProvider)
        .finish(
          _day,
          mood: _mood,
          note: _note.text,
          reasons: {
            for (final row in open)
              if (_kinds.containsKey(row.key))
                row.key: _kinds[row.key] == null
                    ? null
                    : Reason(
                        kind: _kinds[row.key],
                        words: _wordsOf(row.key).text,
                      ),
          },
        );
  }

  Future<void> _saveForMe(List<TodayRow> open) async {
    await _save(open);
    if (!mounted) return;
    showNotice(context, AppText.of(context).yourDayIsSaved);
    context.go('/today');
  }

  Future<void> _preview(List<TodayRow> open) async {
    await _save(open);
    if (!mounted) return;
    setState(() => _saving = false);
    await context.push('/updates/preview?day=$_day');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final routines =
        (_day == ref.watch(todayProvider)
                ? ref.watch(todayRoutinesProvider)
                : ref.watch(routineDaysProvider((from: _day, to: _day))))
            .value ??
        const <RoutineDays>[];
    final readers = canReceive(ref.watch(plansProvider).value ?? const []);
    final updates = ref.watch(updateChoicesProvider).value;
    final rows = rowsOn(_day, routines);
    final count = countOf(rows);
    final open = [
      for (final row in rows)
        if (!row.isDone && !row.result.status.isNeutral) row,
    ];
    final sizes = context.sizes;
    final quiet = sizes.body.copyWith(color: context.palette.quiet);
    final sentence = text.ofDone(count.done, count.total);
    return AppPage(
      title: text.finishYourDay,
      home: '/today',
      subtitle: longDateText(text, _day),
      buttons: [
        if (readers.isEmpty)
          FilledWideButton(
            label: text.saveOnlyForMe,
            onTap: _saving ? null : () => _saveForMe(open),
          )
        else ...[
          FilledWideButton(
            label: text.previewAndSend,
            onTap: _saving ? null : () => _preview(open),
          ),
          OutlineWideButton(
            label: text.saveOnlyForMe,
            outlined: false,
            onTap: _saving ? null : () => _saveForMe(open),
          ),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (rows.isNotEmpty) ...[
            DayBar(
              height: 18,
              parts: [
                for (final row in rows)
                  (colour: colourOf(row.routine), fill: row.fill),
              ],
              label: sentence,
            ),
            ExcludeSemantics(child: Text(sentence, style: quiet)),
            if (open.isNotEmpty) ...[
              SectionTitle(text.stillOpen),
              Text(text.didItAlreadyTapDoneIfNot, style: quiet),
            ] else if (count.total > 0)
              Text(
                text.everythingIsDoneLovely,
                style: sizes.bigSentence.copyWith(color: context.palette.text),
              ),
          ],
          for (final row in open)
            _OpenRoutine(
              key: ValueKey(row.key),
              row: row,
              kind: _kinds[row.key],
              words: _wordsOf(row.key),
              onKind: (kind) => setState(() => _kinds[row.key] = kind),
            ),
          SectionTitle(text.howWasToday),
          EmojiRow(
            choices: moods(text),
            selected: _mood == null ? null : _mood! - 1,
            // A second tap takes it away.
            onSelect: (i) =>
                setState(() => _mood = _mood == i + 1 ? null : i + 1),
          ),
          AppField(
            label: text.aShortNote,
            controller: _note,
            hint: text.oneLineAboutYourDay,
            maxLength: DayNote.maxLength,
            lines: null,
            onChanged: (_) {},
          ),
          if (readers.isNotEmpty && updates != null) ...[
            SectionTitle(text.sendTo),
            const SendTo(),
            RowGroup([
              RowEntry(
                icon: AppIcon.settings,
                title: text.whatTheyWillSee,
                detail: text.doneMissedReasonsMoodAndNote,
                onTap: () => context.push('/updates/auto'),
              ),
              RowEntry.toggle(
                icon: AppIcon.send,
                title: text.sendByItselfEveryDay,
                isOn: updates.isAuto,
                onTap: () => ref
                    .read(updateStoreProvider)
                    .setAuto(
                      isOn: !updates.isAuto,
                      today: ref.read(todayProvider),
                    ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Done after all, or a reason that is only for the person.
class _OpenRoutine extends ConsumerWidget {
  const _OpenRoutine({
    required this.row,
    required this.kind,
    required this.words,
    required this.onKind,
    super.key,
  });

  final TodayRow row;
  final ReasonKind? kind;
  final TextEditingController words;
  final ValueChanged<ReasonKind?> onKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final palette = context.palette;
    final name = RowText.of(
      context,
      ref.watch(phoneZoneProvider),
      now: ref.watch(nowProvider),
    ).title(row);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 10,
              children: [
                Container(
                  width: 14,
                  height: 26,
                  decoration: BoxDecoration(
                    color: colourOf(row.routine).fill,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                Expanded(
                  child: Text(
                    name,
                    style: context.sizes.button.copyWith(color: palette.text),
                  ),
                ),
                Semantics(
                  button: true,
                  label: text.doneNamed(name),
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // A rating needs its answer.
                      if (row.kind == TrackingKind.rating) {
                        unawaited(showLogSheet(context, row));
                      } else {
                        unawaited(ref.read(todayActionsProvider).markDone(row));
                      }
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: Sizes.touchMin,
                        minWidth: Sizes.touchMin,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Text(
                        text.done2,
                        style: context.sizes.chip.copyWith(
                          fontWeight: FontWeight.w600,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ChipRow(onCard: true, [
              for (final reason in ReasonKind.values)
                if (reason != ReasonKind.notRequired)
                  (
                    label: reasonName(text, reason),
                    selected: reason == kind,
                    onTap: () => onKind(reason == kind ? null : reason),
                  ),
            ]),
            if (kind != null)
              AppField(
                label: text.addAFewWordsOptional,
                controller: words,
                maxLength: Reason.maxLength,
                onChanged: (_) {},
              ),
          ],
        ),
      ),
    );
  }
}
