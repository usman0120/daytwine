import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

/// Twelve small months that fill with colour (H2, J2).
class YearGrid extends StatefulWidget {
  const YearGrid({required this.months, required this.onTap, super.key});

  final List<YearMonth> months;
  final ValueChanged<Day> onTap;

  @override
  State<YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<YearGrid> {
  /// A month that did not change is not built again.
  final _drawn = <int, _SmallMonth>{};

  _SmallMonth _month(YearMonth data) {
    final before = _drawn[data.first.month];
    if (before != null && before.data == data) return before;
    return _drawn[data.first.month] = _SmallMonth(
      data,
      onTap: () => widget.onTap(data.first),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Two months fit side by side when the text is large.
    final across = MediaQuery.textScalerOf(context).scale(10) > 15 ? 2 : 3;
    return Column(
      spacing: 14,
      children: [
        for (var row = 0; row < widget.months.length; row += across)
          Row(
            spacing: 12,
            children: [
              for (var i = row; i < row + across; i++)
                Expanded(child: _month(widget.months[i])),
            ],
          ),
      ],
    );
  }
}

class _SmallMonth extends StatelessWidget {
  const _SmallMonth(this.data, {required this.onTap});

  final YearMonth data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final style = context.sizes.detail.copyWith(fontSize: 13, height: 1.4);
    final percent = switch (data.part) {
      null => '',
      final part => NumberFormat.percentPattern(text.localeName).format(part),
    };
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      label: text.percentOf(monthText(text, data.first), percent),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        shortMonthText(text, data.first),
                        maxLines: 1,
                        style: style.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation.weight(600)],
                        ),
                      ),
                    ),
                    Text(percent, style: style.copyWith(color: palette.quiet)),
                  ],
                ),
                const SizedBox(height: 6),
                RepaintBoundary(
                  child: CustomPaint(
                    size: const Size(double.infinity, 5 * 10 + 4 * 2),
                    painter: _DaysPainter(
                      data.fills,
                      full: palette.primary,
                      empty: palette.empty,
                      isMirrored:
                          Directionality.of(context) == TextDirection.rtl,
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

class _DaysPainter extends CustomPainter {
  const _DaysPainter(
    this.fills, {
    required this.full,
    required this.empty,
    required this.isMirrored,
  });

  final List<double?> fills;
  final Color full;
  final Color empty;
  final bool isMirrored;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 2.0;
    const height = 10.0;
    final width = (size.width - 6 * gap) / 7;
    for (final (i, fill) in fills.indexed) {
      final column = isMirrored ? 6 - i % 7 : i % 7;
      final box = RRect.fromRectAndRadius(
        Offset(column * (width + gap), (i ~/ 7) * (height + gap)) &
            Size(width, height),
        const Radius.circular(3),
      );
      // Darker days are fuller days. A missed day stays pale.
      canvas.drawRRect(
        box,
        Paint()
          ..color = fill == null || fill == 0
              ? empty
              : Color.lerp(empty, full, 0.25 + 0.75 * fill)!,
      );
    }
  }

  @override
  bool shouldRepaint(_DaysPainter old) =>
      !identical(old.fills, fills) ||
      old.full != full ||
      old.empty != empty ||
      old.isMirrored != isMirrored;
}
