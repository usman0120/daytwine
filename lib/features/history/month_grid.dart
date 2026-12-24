import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:material_ui/material_ui.dart';

/// A month of days, each with one coloured line for every finished routine.
class MonthGrid extends StatefulWidget {
  const MonthGrid({
    required this.days,
    required this.firstWeekday,
    required this.onTap,
    this.selected,
    super.key,
  });

  final List<MonthDay> days;
  final int firstWeekday;
  final Day? selected;
  final ValueChanged<Day> onTap;

  @override
  State<MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<MonthGrid> {
  /// The same widget again means Flutter leaves that day alone, so only the
  /// days that changed are drawn (J2).
  final _drawn = <int, _DaySquare>{};

  _DaySquare _square(MonthDay data) {
    final isSelected = data.day == widget.selected;
    final before = _drawn[data.day.day];
    if (before != null &&
        before.data == data &&
        before.isSelected == isSelected) {
      return before;
    }
    return _drawn[data.day.day] = _DaySquare(
      data: data,
      isSelected: isSelected,
      onTap: () => widget.onTap(data.day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final first = widget.days.first.day;
    final blanks = first.daysSince(first.weekStart(widget.firstWeekday));
    final cells = <Widget>[
      for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
      for (final day in widget.days) _square(day),
    ];
    final weekStart = first.weekStart(widget.firstWeekday);
    // Seven days must fit side by side, so they grow only a little.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        spacing: 5,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: 5,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        weekdayText(text, weekStart.addDays(i)),
                        style: context.sizes.detail.copyWith(
                          fontSize: 13,
                          color: context.palette.quiet,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var row = 0; row < cells.length; row += 7)
            Row(
              spacing: 5,
              children: [
                for (var i = row; i < row + 7; i++)
                  Expanded(
                    child: i < cells.length
                        ? cells[i]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DaySquare extends StatelessWidget {
  const _DaySquare({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  final MonthDay data;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final date = longDateText(text, data.day);
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      onTap: onTap,
      label: data.isFull
          ? text.fullDay(date)
          : data.isFuture || data.count.total == 0
          ? date
          : text.twoDetails(
              date,
              text.ofDone(data.count.done, data.count.total),
            ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: RepaintBoundary(
          child: Transform.scale(
            scale: isSelected ? 1.06 : 1,
            child: Container(
              height: 58,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: data.isFuture
                    ? null
                    : data.isResting
                    ? palette.empty
                    : palette.surface,
              ),
              foregroundDecoration: isSelected
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: palette.text, width: 3),
                    )
                  : data.isFull && data.hasRing
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: palette.primary, width: 2),
                    )
                  : data.isFuture
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: palette.empty, width: 1.5),
                    )
                  : null,
              child: Column(
                children: [
                  SizedBox(
                    height: 25,
                    child: Center(
                      child: FittedBox(
                        child: Text(
                          '${data.day.day}',
                          style:
                              (isSelected
                                      ? context.sizes.smallButton
                                      : context.sizes.chip)
                                  .copyWith(
                                    fontSize: 14,
                                    height: 1.2,
                                    color: data.isFuture
                                        ? palette.quiet
                                        : palette.text,
                                  ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _LinesPainter(data.colours),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The first routine is at the bottom.
class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.colours);

  final List<RoutineColour> colours;

  @override
  void paint(Canvas canvas, Size size) {
    var bottom = size.height - 5;
    for (final colour in colours) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          5,
          bottom - 4,
          size.width - 5,
          bottom,
          const Radius.circular(2),
        ),
        Paint()..color = colour.fill,
      );
      bottom -= 5.5;
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => !identical(old.colours, colours);
}
