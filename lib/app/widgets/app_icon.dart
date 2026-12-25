import 'package:material_ui/material_ui.dart';

/// The line icons of the design, drawn from their path text.
enum AppIcon {
  today('M4 13a8 8 0 0 1 16 0M2 18h20M7 22h10'),
  calendar('M4 6h16v14H4zM4 11h16M9 3v5M15 3v5'),
  people(
    'M8 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM2 20c0-3.5 2.6-6 6-6s6 2.5 6 6 '
    'M16 11a3 3 0 1 0 0-6M17 14c3 .4 5 2.7 5 6',
  ),
  settings(
    'M4 7h10M18 7h2M4 17h2M10 17h10M16 5a2 2 0 1 0 0 4 2 2 0 0 0 0-4z '
    'M8 15a2 2 0 1 0 0 4 2 2 0 0 0 0-4z',
  ),
  bell('M6 17V11a6 6 0 0 1 12 0v6l2 2H4zM10 22h4'),
  edit('M4 20l1-4L16 5l3 3L8 19z'),
  grid('M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z'),
  globe(
    'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18 '
    'M12 3c5 5 5 13 0 18M12 3c-5 5-5 13 0 18',
  ),
  download('M12 4v11M7.5 10.5L12 15l4.5-4.5M4 20h16'),
  info('M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 11v6M12 7.5h.01'),
  clock('M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3.5 2'),
  chart('M4 20V10M10 20V4M16 20v-8M21 20H2'),
  person('M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-4 3.5-7 8-7s8 3 8 7'),
  contrast('M12 3a9 9 0 1 0 0 18V3z'),
  lock('M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3'),
  help(
    'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM9.5 9.5 '
    'a2.5 2.5 0 1 1 3.5 2.3c-.7.3-1 .8-1 1.7M12 17h.01',
  ),
  document('M6 3h9l4 4v14H6zM9 12h7M9 16h7'),
  moon('M20 14A8.5 8.5 0 1 1 10 4a7 7 0 0 0 10 10z'),
  send('M4 12l16-8-5 17-4-7z'),
  goal('M5 21V4h12l-2 4 2 4H5'),
  star(
    'M12 3l2.6 5.7 6.2.7-4.6 4.2 1.3 6.1L12 16.6 6.5 19.7l1.3-6.1 '
    'L3.2 9.4l6.2-.7z',
  ),
  more(
    'M4.6 12a.6.6 0 1 0 1.2 0a.6.6 0 1 0-1.2 0zM11.4 12 '
    'a.6.6 0 1 0 1.2 0a.6.6 0 1 0-1.2 0zM18.2 12a.6.6 0 1 0 1.2 0 '
    'a.6.6 0 1 0-1.2 0z',
  ),
  archive('M5 7h14M9 7V4h6v3M7 7l1 13h8l1-13'),
  link(
    'M10 14a4 4 0 0 0 6 0l3-3a4 4 0 0 0-6-6l-1 1M14 10 '
    'a4 4 0 0 0-6 0l-3 3a4 4 0 0 0 6 6l1-1',
  ),
  child(
    'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM6 21v-3a6 6 0 0 1 12 0v3 '
    'M9 21v-3M15 21v-3',
  ),
  warning('M12 4l9 16H3zM12 10v4M12 17h.01'),
  heart('M12 20S4 15 4 9a4 4 0 0 1 8-1.5A4 4 0 0 1 20 9c0 6-8 11-8 11z'),
  pause('M8 5v14M16 5v14'),
  play('M8 5l11 7-11 7z'),
  signOut('M10 4H5v16h5M14 8l4 4-4 4M18 12H9'),
  tick('M4.5 12.8l5.1 5.1L19.5 7.2'),
  minus('M3.7 12h16.6'),
  cross('M6 6l12 12M18 6L6 18'),

  /// Towards the end side. Mirrored in right-to-left languages.
  forward('M9 5l7 7-7 7'),

  /// Towards the start side. Mirrored in right-to-left languages.
  back('M15 5l-7 7 7 7'),
  plus('M12 3.7v16.6M3.7 12h16.6');

  AppIcon(this._data);

  final String _data;

  /// Drawn on a 24 by 24 grid.
  Path get path => _paths[this] ??= parsePath(_data);
  static final _paths = <AppIcon, Path>{};
}

class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    required this.colour,
    this.size = 24,
    this.stroke = 2.1,
    super.key,
  });

  final AppIcon icon;
  final Color colour;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(icon, colour, stroke),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.colour, this.stroke);

  final AppIcon icon;
  final Color colour;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        icon.path,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.colour != colour || old.stroke != stroke;
}

/// Reads the SVG path commands the design uses: M, L, H, V, C, S, A and Z.
Path parsePath(String data) {
  final path = Path();
  final tokens = RegExp(r'[a-zA-Z]|-?(?:\d*\.\d+|\d+)')
      .allMatches(data)
      .map((m) => m[0]!)
      .toList();
  var i = 0;
  double next() => double.parse(tokens[i++]);
  var command = '';
  var at = Offset.zero;
  var start = Offset.zero;
  Offset? lastControl;

  while (i < tokens.length) {
    if (RegExp('[a-zA-Z]').hasMatch(tokens[i])) command = tokens[i++];
    final from = command == command.toLowerCase() ? at : Offset.zero;
    Offset point() => from + Offset(next(), next());
    Offset? control;
    switch (command.toUpperCase()) {
      case 'M':
        at = start = point();
        path.moveTo(at.dx, at.dy);
        // More pairs after a move are lines.
        command = command == 'm' ? 'l' : 'L';
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(from.dx + next(), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, from.dy + next());
        path.lineTo(at.dx, at.dy);
      case 'C' || 'S':
        final first = command.toUpperCase() == 'C'
            ? point()
            : at * 2 - (lastControl ?? at);
        control = point();
        at = point();
        path.cubicTo(first.dx, first.dy, control.dx, control.dy, at.dx, at.dy);
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final rotation = next();
        final large = next() == 1;
        final clockwise = next() == 1;
        at = point();
        path.arcToPoint(
          at,
          radius: radius,
          rotation: rotation,
          largeArc: large,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        at = start;
      default:
        throw FormatException('Unknown path command', command);
    }
    lastControl = control;
  }
  return path;
}
