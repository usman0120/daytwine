import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the sky's colour behind the phone's clock and battery, so they stay
/// readable when the day line scrolls under them.
class SkyStatusBar extends StatelessWidget {
  const SkyStatusBar({required this.sky, super.key});

  final Sky sky;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: sky.phase == SkyPhase.night
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.sky,
      height: MediaQuery.paddingOf(context).top,
      color: SkyColours.values.byName(sky.phase.name).air,
    ),
  );
}

/// The sky is now: it opens Today and carries the day's one sentence (J5).
class SkyHeader extends StatelessWidget {
  const SkyHeader({
    required this.sky,
    required this.date,
    required this.sentence,
    this.onNotifications,
    this.hasBell = true,
    this.news = 0,
    this.atTop = true,
    super.key,
  });

  /// The hills at the bottom, which the words must not cover.
  static const double _hills = 80;

  final Sky sky;
  final String date;
  final String sentence;

  /// Null while there is nothing to open.
  final VoidCallback? onNotifications;
  final bool hasBell;

  /// How many notifications were not read.
  final int news;

  /// It also fills the space behind the phone's clock.
  final bool atTop;

  @override
  Widget build(BuildContext context) {
    final colours = SkyColours.values.byName(sky.phase.name);
    final statusBar = atTop ? MediaQuery.paddingOf(context).top : 0.0;
    final flip = Directionality.of(context) == TextDirection.rtl;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: colours.air),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.sky,
      builder: (context, air, child) => CustomPaint(
        painter: SkyPainter(
          air: air ?? colours.air,
          colours: colours,
          along: sky.along,
          flip: flip,
        ),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 206 + statusBar),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            Sizes.screenEdge,
            22 + statusBar,
            Sizes.screenEdge,
            _hills,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: context.sizes.detail.copyWith(color: colours.ink),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(
                        sentence,
                        style: context.sizes.daySentence.copyWith(
                          color: colours.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasBell) ...[
                const SizedBox(width: 8),
                _Bell(colours: colours, news: news, onTap: onNotifications),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell({required this.colours, required this.news, required this.onTap});

  final SkyColours colours;
  final int news;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    // Its own stop for TalkBack, not a part of the date.
    container: true,
    button: true,
    enabled: onTap != null,
    label: news == 0
        ? AppText.of(context).notifications
        : AppText.of(context).notificationsNew(news),
    child: Material(
      color: colours.chip,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: Sizes.touchMin,
          child: Stack(
            children: [
              Center(
                child: AppIconView(AppIcon.bell, colour: colours.ink, size: 22),
              ),
              if (news > 0)
                PositionedDirectional(
                  top: 11,
                  end: 12,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: RoutineColour.rose.fill,
                      shape: BoxShape.circle,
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

/// Flat shapes only: the path of the sun, the sun or moon, and two hills.
class SkyPainter extends CustomPainter {
  const SkyPainter({
    required this.air,
    required this.colours,
    required this.along,
    required this.flip,
  });

  /// The drawing is 390 wide, and the hills stand on its bottom edge at 206.
  static const _width = 390.0;
  static const _height = 206.0;
  static const _pathStart = Offset(-10, 184);
  static const _pathTop = Offset(195, 40);
  static const _pathEnd = Offset(400, 184);

  static final Path _far = Path()
    ..moveTo(0, 170)
    ..quadraticBezierTo(70, 126, 150, 158)
    ..quadraticBezierTo(230, 190, 300, 144)
    ..quadraticBezierTo(370, 98, 390, 162)
    ..lineTo(390, 206)
    ..lineTo(0, 206)
    ..close();
  static final Path _near = Path()
    ..moveTo(0, 192)
    ..quadraticBezierTo(90, 158, 190, 184)
    ..quadraticBezierTo(290, 210, 390, 176)
    ..lineTo(390, 206)
    ..lineTo(0, 206)
    ..close();

  final Color air;
  final SkyColours colours;
  final double along;
  final bool flip;

  static Offset _onPath(double t) =>
      _pathStart * ((1 - t) * (1 - t)) +
      _pathTop * (2 * t * (1 - t)) +
      _pathEnd * (t * t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = air);
    if (flip) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..translate(0, size.height - _height)
      ..scale(size.width / _width, 1);

    final dot = Paint()..color = colours.ink.withValues(alpha: 0.28);
    for (var i = 0; i <= 44; i++) {
      canvas.drawCircle(_onPath(i / 44), 1.4, dot);
    }
    // Undo the stretch, so the sun stays round on any width.
    final stretch = size.width / _width;
    canvas
      ..save()
      ..scale(1 / stretch, 1)
      ..drawCircle(
        _onPath(along).scale(stretch, 1),
        25,
        Paint()..color = colours.sun,
      )
      ..restore()
      ..drawPath(_far, Paint()..color = colours.far)
      ..drawPath(_near, Paint()..color = colours.near);
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.air != air ||
      old.colours != colours ||
      old.along != along ||
      old.flip != flip;
}
