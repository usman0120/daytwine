import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

typedef StripDay = ({
  String weekday,
  String number,
  double fill,
  bool selected,

  /// What TalkBack says, such as "Monday 25 January, 7 of 8 done".
  String label,
  VoidCallback onTap,
});

/// The last seven days, each with a small bar of how full it was.
class DayStrip extends StatelessWidget {
  const DayStrip({required this.days, this.hasMargin = true, super.key});

  static const double _gap = 6;

  final List<StripDay> days;

  /// False inside a page that already has margins.
  final bool hasMargin;

  @override
  Widget build(BuildContext context) => Padding(
    // Half of every gap belongs to a day, so each target is over 48 wide.
    padding: EdgeInsets.symmetric(
      horizontal: hasMargin ? Sizes.screenEdge - _gap / 2 : 0,
    ),
    // Seven days must fit side by side, so they grow only a little.
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final day in days) Expanded(child: _Day(day))],
        ),
      ),
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day(this.day);

  final StripDay day;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sizes = context.sizes;
    return Semantics(
      button: true,
      selected: day.selected,
      label: day.label,
      excludeSemantics: true,
      onTap: day.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: day.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DayStrip._gap / 2),
          child: Container(
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.fromLTRB(3, 7, 3, 6),
            foregroundDecoration: day.selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.primary, width: 3),
                  )
                : null,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    _Fitted(
                      day.weekday,
                      sizes.smallest.copyWith(color: palette.quiet),
                    ),
                    _Fitted(
                      day.number,
                      sizes.stripDay.copyWith(color: palette.text),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: SizedBox(
                      height: 5,
                      width: double.infinity,
                      child: ColoredBox(
                        color: palette.empty,
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: day.fill,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: palette.primary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One line that shrinks to the width of a day rather than being cut off.
class _Fitted extends StatelessWidget {
  const _Fitted(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    // Single words do not need the taller lines of Urdu.
    child: Text(text, maxLines: 1, style: style.copyWith(height: 1.35)),
  );
}
