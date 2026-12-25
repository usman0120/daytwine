import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/words.dart';
import 'package:material_ui/material_ui.dart';

/// How far a list of steps is, one part for each step.
class StepBars extends StatelessWidget {
  const StepBars(this.done, {super.key});

  final List<bool> done;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final isDone in done)
        Expanded(
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: isDone ? context.palette.primary : context.palette.empty,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
    ],
  );
}

/// The drawing of a step from a pack. A step the person wrote has none, so it
/// shows its number.
class StepPicture extends StatelessWidget {
  const StepPicture(
    this.id, {
    required this.number,
    required this.colour,
    super.key,
  });

  /// The star at the end of the list.
  const StepPicture.star({super.key}) : id = 'star', number = 0, colour = null;

  static const double size = 220;

  final String id;
  final int number;
  final RoutineColour? colour;

  @override
  Widget build(BuildContext context) {
    if (_drawings[id] case final drawing?) {
      return ExcludeSemantics(
        child: CustomPaint(
          size: const Size.square(size),
          painter: _DrawingPainter(drawing),
        ),
      );
    }
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: colour!.fill, shape: BoxShape.circle),
        child: FittedBox(
          child: Text(
            numberText(AppText.of(context), number.toDouble()),
            style: context.sizes.dial.copyWith(
              fontSize: 96,
              color: colour!.onFill,
            ),
          ),
        ),
      ),
    );
  }
}

/// Two filled shapes and some lines on a round ground, 120 wide.
class _Drawing {
  _Drawing(int ground, int first, int second, String a, String b, String line)
    : ground = Color(ground),
      first = Color(first),
      second = Color(second),
      a = parsePath(a),
      b = parsePath(b),
      line = parsePath(line);

  final Color ground;
  final Color first;
  final Color second;
  final Path a;
  final Path b;
  final Path line;
}

final _drawings = <String, _Drawing>{
  'wake': _Drawing(
    0xFFF9D66B,
    0xFFF08A4B,
    0xFFFFF3C9,
    'M60 32a26 26 0 1 0 .1 0Z',
    'M22 80h76v12H22Z',
    'M60 16v7M32 30l5 5M88 30l-5 5',
  ),
  'brush': _Drawing(
    0xFFA9DAEC,
    0xFFFFFFFF,
    0xFFC9446E,
    'M66 34h28v18H66Z',
    'M20 52h74a6 6 0 0 1 6 6v2a6 6 0 0 1-6 6H20a7 7 0 0 1 0-14Z',
    'M72 34v12M80 34v12M88 34v12M40 80h.1M54 88h.1M70 80h.1',
  ),
  'dress': _Drawing(
    0xFFF2B8A0,
    0xFF3B56A8,
    0xFFF7C93F,
    'M42 28L22 42l10 16 8-5v38h40V53l8 5 10-16-20-14c-6 10-30 10-36 0Z',
    'M40 66h40v10H40Z',
    '',
  ),
  'eat': _Drawing(
    0xFFA8D8B4,
    0xFFFFFFFF,
    0xFFE0A021,
    'M22 60h76c0 22-16 34-38 34S22 82 22 60Z',
    'M28 60c4-14 18-16 23-7 7-12 23-8 25 0 8-5 14 0 16 7Z',
    'M46 38c-5-6 5-8 0-14M66 38c-5-6 5-8 0-14',
  ),
  // A box with a ball and a block going in.
  'tidy': _Drawing(
    0xFFD8CDF0,
    0xFFE0A021,
    0xFFC9446E,
    'M26 60h68l-6 34H32Z',
    'M46 32a12 12 0 1 0 .1 0ZM66 36h20v20H66Z',
    'M26 60h68M60 72v10',
  ),
  // A tub with bubbles.
  'bath': _Drawing(
    0xFFA9DAEC,
    0xFFFFFFFF,
    0xFF2E86B8,
    'M20 58h80v6c0 18-10 28-24 28H44C30 92 20 82 20 64Z',
    'M40 44a9 9 0 1 0 .1 0ZM60 36a11 11 0 1 0 .1 0ZM79 45a8 8 0 1 0 .1 0Z',
    'M20 58h80M36 92v6M84 92v6',
  ),
  // An open book under a small moon.
  'story': _Drawing(
    0xFFB9C4EE,
    0xFFFFFFFF,
    0xFFF7C93F,
    'M60 54C50 46 34 46 22 50v38c12-4 28-4 38 4 10-8 26-8 38-4V50c-12-4-28-4-38 4Z',
    'M64 16a13 13 0 1 0 13 17 11 11 0 0 1-13-17Z',
    'M60 54v38M32 62c6-1 12-1 18 1M32 72c6-1 12-1 18 1M70 63c6-2 12-2 18-1M70 73c6-2 12-2 18-1',
  ),
  // An apple.
  'snack': _Drawing(
    0xFFF9D66B,
    0xFFC9446E,
    0xFF35855B,
    'M60 46c-8-7-30-6-30 18 0 18 12 32 21 32 4 0 6-2 9-2s5 2 9 2c9 0 21-14 21-32 0-24-22-25-30-18Z',
    'M62 34c2-12 12-16 22-14 0 10-10 16-22 14Z',
    'M60 46c0-6-1-10-4-14',
  ),
  // A page and a pencil.
  'homework': _Drawing(
    0xFFA8D8B4,
    0xFFFFFFFF,
    0xFFF08A4B,
    'M32 24h44v72H32Z',
    'M88 36l10 6-24 42-11 6 1-12Z',
    'M42 40h24M42 52h24M42 64h16',
  ),
  // A ball.
  'play': _Drawing(
    0xFFF2B8A0,
    0xFFFFFFFF,
    0xFF2E86B8,
    'M60 26a34 34 0 1 0 .1 0Z',
    'M60 26c-12 12-16 22-16 34s4 22 16 34c12-12 16-22 16-34s-4-22-16-34Z',
    'M26 60h68',
  ),
  'star': _Drawing(
    0xFFD8CDF0,
    0xFF7A5A9E,
    0xFF7A5A9E,
    'M60 26l9 20 22 2-16 15 4 22-19-11-19 11 4-22-16-15 22-2Z',
    '',
    'M50 60l8 8 14-15',
  ),
};

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.drawing);

  final _Drawing drawing;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 120)
    ..drawCircle(const Offset(60, 60), 58, Paint()..color = drawing.ground)
    ..drawPath(drawing.a, Paint()..color = drawing.first)
    ..drawPath(drawing.b, Paint()..color = drawing.second)
    ..drawPath(
      drawing.line,
      Paint()
        ..color = const Color(0xFF14283A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

  @override
  bool shouldRepaint(_DrawingPainter old) => old.drawing != drawing;
}
