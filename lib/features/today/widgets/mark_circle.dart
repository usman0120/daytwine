import 'dart:math' as math;

import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shape tells them apart, not only colour: filled, hollow or dashed.
enum RowMark { open, done, excused }

/// The circle of a routine. It pops once when the routine becomes done (J1).
class MarkCircle extends StatefulWidget {
  const MarkCircle({required this.mark, required this.colour, super.key});

  final RowMark mark;
  final RoutineColour colour;

  @override
  State<MarkCircle> createState() => _MarkCircleState();
}

class _MarkCircleState extends State<MarkCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: Motion.circle,
    value: 1,
  );
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween<double>(begin: 0.6, end: 1.18), weight: 60),
    TweenSequenceItem(tween: Tween<double>(begin: 1.18, end: 1), weight: 40),
  ]).animate(_pop);

  @override
  void didUpdateWidget(MarkCircle old) {
    super.didUpdateWidget(old);
    final becameDone = old.mark != RowMark.done && widget.mark == RowMark.done;
    if (becameDone && !MediaQuery.disableAnimationsOf(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final excused = widget.mark == RowMark.excused;
    return ScaleTransition(
      scale: _scale,
      child: CustomPaint(
        size: const Size.square(Sizes.circle),
        painter: _MarkPainter(
          mark: widget.mark,
          fill: widget.mark == RowMark.done
              ? widget.colour.fill
              : palette.background,
          ring: excused
              ? palette.edge
              : widget.colour.ring(Theme.of(context).brightness),
          ink: excused ? palette.quiet : widget.colour.onFill,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.mark,
    required this.fill,
    required this.ring,
    required this.ink,
  });

  static const double _ringWidth = 3;
  static const _dashes = 12;

  final RowMark mark;
  final Color fill;
  final Color ring;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(centre, radius, Paint()..color = fill);

    final edge = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringWidth;
    final ringRadius = radius - _ringWidth / 2;
    if (mark == RowMark.excused) {
      const step = 2 * math.pi / _dashes;
      final box = Rect.fromCircle(center: centre, radius: ringRadius);
      for (var i = 0; i < _dashes; i++) {
        canvas.drawArc(box, i * step, step * 0.6, false, edge);
      }
    } else {
      canvas.drawCircle(centre, ringRadius, edge);
    }

    final path = switch (mark) {
      RowMark.open => null,
      RowMark.done =>
        Path()
          ..moveTo(3, 8.5)
          ..lineTo(6.4, 11.9)
          ..lineTo(13, 4.8),
      RowMark.excused =>
        Path()
          ..moveTo(4, 8)
          ..lineTo(12, 8),
    };
    if (path == null) return;
    canvas.drawPath(
      path.shift(centre - const Offset(8, 8)),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark ||
      old.fill != fill ||
      old.ring != ring ||
      old.ink != ink;
}
