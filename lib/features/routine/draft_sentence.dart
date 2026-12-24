import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/routine/number_box.dart';
import 'package:material_ui/material_ui.dart';

enum _Part { amount, repeat, time }

/// "I'll do it once every day any time". Tapping a part opens its choices
/// just below the sentence.
class DraftSentence extends StatefulWidget {
  const DraftSentence({
    required this.draft,
    required this.today,
    required this.onChanged,
    this.choosesKind = false,
    this.fixedUnit = false,
    this.hasPrayers = false,
    super.key,
  });

  final RoutineDraft draft;
  final Day today;
  final ValueChanged<RoutineDraft> onChanged;

  /// In Quick add the amount also decides how it is tracked.
  final bool choosesKind;
  final bool fixedUnit;

  /// Whether a time may be tied to a prayer.
  final bool hasPrayers;

  @override
  State<DraftSentence> createState() => _DraftSentenceState();
}

class _DraftSentenceState extends State<DraftSentence> {
  _Part? _open;

  RoutineDraft get _draft => widget.draft;

  bool get _hasAmount =>
      widget.choosesKind ||
      const {
        TrackingKind.count,
        TrackingKind.timer,
        TrackingKind.clock,
      }.contains(_draft.kind);

  @override
  Widget build(BuildContext context) {
    final words = DraftWords.of(context);
    final open = _open == _Part.amount && !_hasAmount ? null : _open;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppText.of(context).illDoIt,
              style: context.sizes.input.copyWith(color: context.palette.text),
            ),
            for (final (part, label) in [
              (_Part.amount, words.amount(_draft)),
              (_Part.repeat, words.repeat(_draft.repeat)),
              // "By 11 PM" already says when.
              if (_draft.kind != TrackingKind.clock)
                (_Part.time, words.times(_draft.timesInOrder)),
            ])
              _PartButton(
                label: label,
                open: part == open,
                onTap: part == _Part.amount && !_hasAmount
                    ? null
                    : () => setState(() => _open = part == _open ? null : part),
              ),
          ],
        ),
        if (open != null)
          switch (open) {
            _Part.amount => _AmountChoices(widget),
            _Part.repeat => _RepeatChoices(widget),
            _Part.time => _TimeChoices(widget),
          },
      ],
    );
  }
}

class _PartButton extends StatelessWidget {
  const _PartButton({
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: open
          ? BorderSide(color: palette.primary, width: 2)
          : BorderSide.none,
    );
    return Semantics(
      button: onTap != null,
      expanded: onTap == null ? null : open,
      child: Material(
        color: palette.empty,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: context.sizes.button.copyWith(color: palette.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The time picker of the phone's own style, in minutes after midnight.
Future<int?> pickTime(BuildContext context, int start) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
  );
  return time == null ? null : time.hour * 60 + time.minute;
}

class _AmountChoices extends StatelessWidget {
  const _AmountChoices(this.parent);

  final DraftSentence parent;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final draft = parent.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        if (parent.choosesKind)
          ChipRow([
            for (final (kind, name) in [
              (TrackingKind.tick, text.tick),
              (TrackingKind.count, text.count),
              (TrackingKind.timer, text.timer),
              (TrackingKind.clock, text.clockTime),
            ])
              (
                label: name,
                selected: kind == draft.kind,
                onTap: () => parent.onChanged(draft.withKind(kind)),
              ),
          ]),
        if (draft.kind == TrackingKind.count ||
            draft.kind == TrackingKind.timer)
          NumberBox(
            key: ValueKey(draft.kind),
            label: draft.kind == TrackingKind.timer
                ? text.minutesLabel
                : text.target,
            value: draft.target,
            max: draft.kind == TrackingKind.timer
                ? 24 * 60
                : RoutineDraft.maxTarget,
            onChanged: (value) =>
                parent.onChanged(draft.copyWith(target: value)),
          ),
        if (draft.kind == TrackingKind.count && !parent.fixedUnit)
          _UnitChoices(parent),
        if (draft.kind == TrackingKind.clock)
          ChipRow([
            (
              label: text.chooseTheTime,
              selected: false,
              onTap: () async {
                final time = await pickTime(context, draft.target.round());
                if (time == null) return;
                // Midnight would be the first minute of the day.
                parent.onChanged(
                  draft.copyWith(target: time == 0 ? 1 : time.toDouble()),
                );
              },
            ),
          ]),
      ],
    );
  }
}

class _UnitChoices extends StatefulWidget {
  const _UnitChoices(this.parent);

  final DraftSentence parent;

  @override
  State<_UnitChoices> createState() => _UnitChoicesState();
}

class _UnitChoicesState extends State<_UnitChoices> {
  late final _own = TextEditingController(
    text: knownUnits.contains(widget.parent.draft.unit)
        ? ''
        : widget.parent.draft.unit,
  );

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _choose(String? unit) =>
      widget.parent.onChanged(widget.parent.draft.copyWith(unit: () => unit));

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        ChipRow([
          for (final unit in [null, ...knownUnits])
            (
              label: unit == null ? text.unitTimes : unitName(text, unit),
              selected: widget.parent.draft.unit == unit,
              onTap: () {
                _own.clear();
                _choose(unit);
              },
            ),
        ]),
        AppField(
          label: text.anotherUnit,
          controller: _own,
          maxLength: RoutineDraft.maxUnitLength,
          onChanged: (typed) =>
              _choose(typed.trim().isEmpty ? null : typed.trim()),
        ),
      ],
    );
  }
}

class _RepeatChoices extends StatelessWidget {
  const _RepeatChoices(this.parent);

  final DraftSentence parent;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final rule = parent.draft.repeat;
    final start = parent.draft.start < parent.today
        ? parent.today
        : parent.draft.start;
    void choose(RepeatRule next) =>
        parent.onChanged(parent.draft.copyWith(repeat: next));
    // The week starts where the person's language starts it.
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        ChipRow([
          for (final (name, selected, next) in <(String, bool, RepeatRule)>[
            (text.everyDay2, rule is Daily, const Daily()),
            (
              text.chosenDays,
              rule is Weekdays,
              Weekdays(const {1, 2, 3, 4, 5}),
            ),
            (text.timesAWeekChoice, rule is TimesPerWeek, TimesPerWeek(3)),
            (text.everyFewDays, rule is EveryNDays, EveryNDays(2)),
            (text.onceAMonthChoice, rule is Monthly, Monthly(start.day)),
            (text.onceAYear, rule is Yearly, Yearly(start.month, start.day)),
            (text.justOnce, rule is Once, Once(start)),
          ])
            (
              label: name,
              selected: selected,
              onTap: selected ? () {} : () => choose(next),
            ),
        ]),
        ...switch (rule) {
          Daily() => const [],
          Weekdays(:final days) => [
            ChipRow([
              for (var i = 0; i < 7; i++)
                // The first day counts from Sunday, ours from Monday.
                if ((first + i + 6) % 7 + 1 case final day)
                  (
                    label: words.weekday(day),
                    selected: days.contains(day),
                    onTap: () {
                      final next = days.contains(day)
                          ? days.difference({day})
                          : {...days, day};
                      // One day must stay.
                      if (next.isNotEmpty) choose(Weekdays(next));
                    },
                  ),
            ]),
          ],
          TimesPerWeek(:final times) => [
            NumberBox(
              key: const ValueKey('week'),
              label: text.timesWeek,
              value: times.toDouble(),
              max: 7,
              onChanged: (n) => choose(TimesPerWeek(_whole(n))),
            ),
          ],
          EveryNDays(:final days) => [
            NumberBox(
              key: const ValueKey('every'),
              label: text.daysBetween,
              value: days.toDouble(),
              max: 365,
              onChanged: (n) => choose(EveryNDays(_whole(n))),
            ),
          ],
          Monthly(:final dayOfMonth) => [
            NumberBox(
              key: const ValueKey('month'),
              label: text.dayOfTheMonth,
              value: dayOfMonth.toDouble(),
              max: 31,
              onChanged: (n) => choose(Monthly(_whole(n))),
            ),
            if (dayOfMonth > 28)
              Text(
                text.shortMonthsUseTheirLastDay,
                style: context.sizes.detail.copyWith(
                  color: context.palette.quiet,
                ),
              ),
          ],
          Yearly() || Once() => [
            ChipRow([
              (
                label: text.chooseADate,
                selected: false,
                onTap: () async {
                  final day = await pickDay(
                    context,
                    shown: rule is Once && rule.day >= start ? rule.day : start,
                    first: start,
                  );
                  if (day == null) return;
                  choose(rule is Once ? Once(day) : Yearly(day.month, day.day));
                },
              ),
            ]),
          ],
        },
      ],
    );
  }

  /// An empty box counts as 1 until something is typed.
  static int _whole(double number) => number < 1 ? 1 : number.floor();
}

/// Asks for a date from [first] on, up to ten years ahead.
Future<Day?> pickDay(
  BuildContext context, {
  required Day shown,
  required Day first,
}) async {
  final date = await showDatePicker(
    context: context,
    initialDate: DateTime(shown.year, shown.month, shown.day),
    firstDate: DateTime(first.year, first.month, first.day),
    lastDate: DateTime(first.year + 10, 12, 31),
  );
  return date == null ? null : Day(date.year, date.month, date.day);
}

class _TimeChoices extends StatelessWidget {
  const _TimeChoices(this.parent);

  final DraftSentence parent;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final slots = parent.draft.slots;

    void toggle(SlotTime time) {
      final next = time is AnyTime
          ? const <SlotTime>[AnyTime()]
          : slots.contains(time)
          ? [...slots.where((s) => s != time)]
          : [...slots.where((s) => s is! AnyTime), time];
      if (next.length > RoutineDraft.maxTimes) return;
      parent.onChanged(
        parent.draft.copyWith(slots: next.isEmpty ? const [AnyTime()] : next),
      );
    }

    final tied = slots.whereType<PrayerTied>().toList();
    final chips = ChipRow([
      for (final (time, name) in <(SlotTime, String)>[
        (const AnyTime(), text.anyTime),
        (const PartOfDay(DayPart.morning), text.morning),
        (const PartOfDay(DayPart.noon), text.noon),
        (const PartOfDay(DayPart.afternoon), text.afternoon),
        (const PartOfDay(DayPart.evening), text.evening),
        for (final slot in slots)
          if (slot is ExactTime) (slot, words.clock(slot.minutes)),
        for (final slot in tied) (slot, words.times([slot])),
        if (parent.hasPrayers)
          for (final prayer in Prayer.values)
            if (tied.every((t) => t.prayer != prayer))
              (PrayerTied(prayer), prayerName(text, prayer)),
      ])
        (
          label: name,
          selected: slots.contains(time),
          onTap: () => toggle(time),
        ),
      (
        label: text.chooseTheTime,
        selected: false,
        onTap: () async {
          final minutes = await pickTime(context, 18 * 60);
          if (minutes == null) return;
          final time = ExactTime(minutes);
          if (!slots.contains(time)) toggle(time);
        },
      ),
    ]);
    if (tied.length != 1) return chips;
    // One prayer time can come a little earlier or later.
    final time = tied.single;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        chips,
        SectionTitle(prayerName(text, time.prayer)),
        ChipRow([
          for (final by in const [-15, 0, 15, 30, 60])
            (
              label: switch (by) {
                0 => text.whenItStarts,
                > 0 => text.minutesAfter(by),
                _ => text.minutesBefore(-by),
              },
              selected: time.offset == by,
              onTap: () => parent.onChanged(
                parent.draft.copyWith(
                  slots: [
                    for (final slot in slots)
                      if (slot == time) PrayerTied(time.prayer, by) else slot,
                  ],
                ),
              ),
            ),
        ]),
      ],
    );
  }
}
