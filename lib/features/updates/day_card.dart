import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/review_screen.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One day as a picture with a place for a stamp (U2, U6).
class DayCard extends StatelessWidget {
  const DayCard({
    required this.title,
    required this.day,
    required this.card,
    required this.sky,
    this.stamp,
    this.lines = const [],
    this.onTap,
    this.isFresh = false,
    super.key,
  });

  final String title;
  final Day day;
  final DailyCard card;

  /// The sky at the time it was sent.
  final Sky sky;
  final String? stamp;

  /// What was answered.
  final List<String> lines;
  final VoidCallback? onTap;

  /// The stamp was put on it just now.
  final bool isFresh;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final colours = SkyColours.values.byName(sky.phase.name);
    final quiet = sizes.note.copyWith(color: palette.quiet);
    final said = card.total > 0
        ? text.ofDone(card.done, card.total)
        : text.done5(numberText(text, card.done.toDouble()));
    return Semantics(
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x240A1620),
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomPaint(
                  painter: _HillsPainter(
                    colours,
                    flip: Directionality.of(context) == TextDirection.rtl,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 96),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        12,
                        14,
                        12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  longDateText(text, day),
                                  style: sizes.detail.copyWith(
                                    color: colours.ink,
                                  ),
                                ),
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: sizes.section.copyWith(
                                    fontSize: 20,
                                    color: colours.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _StampPlace(
                            stamp,
                            line: colours.ink,
                            isFresh: isFresh,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      if (card.hasBar) ...[
                        if (card.items.isNotEmpty)
                          ExcludeSemantics(
                            child: DayBar(
                              height: 10,
                              label: said,
                              parts: [
                                for (final item in card.items)
                                  (
                                    colour:
                                        RoutineColour.values
                                            .asNameMap()[item.colour] ??
                                        RoutineColour.indigo,
                                    fill: item.fill,
                                  ),
                              ],
                            ),
                          ),
                        Text(
                          said,
                          style: sizes.button.copyWith(color: palette.text),
                        ),
                      ],
                      for (final item in card.withReason)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Container(
                              width: 10,
                              height: 20,
                              decoration: BoxDecoration(
                                color: fillOf(item.colour),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: item.title,
                                  style: quiet.copyWith(color: palette.text),
                                  children: [
                                    TextSpan(
                                      text: '  ${_reason(text, item.reason!)}',
                                      style: quiet,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (card.stillOpen.isNotEmpty)
                        Text(
                          text.replyLine(
                            text.stillOpen,
                            card.stillOpen
                                .map((i) => i.title)
                                .join(text.listComma),
                          ),
                          style: quiet,
                        ),
                      if (card.mood != null || card.note.isNotEmpty) ...[
                        Divider(height: 1, thickness: 1, color: palette.empty),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (card.mood case final mood?)
                                TextSpan(
                                  text: '${moods(text)[mood - 1].$1} ',
                                  semanticsLabel: moods(text)[mood - 1].$2,
                                ),
                              TextSpan(text: card.note),
                            ],
                          ),
                          style: sizes.body.copyWith(color: palette.text),
                        ),
                      ],
                      for (final line in lines)
                        Text(
                          line,
                          style: sizes.note.copyWith(
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation.weight(500)],
                            color: palette.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _reason(AppText text, Reason reason) => [
    if (reason.kind case final kind?) reasonName(text, kind),
    if (reason.words.isNotEmpty) reason.words,
  ].join(text.listComma);
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter(this.colours, {required this.flip});

  final SkyColours colours;
  final bool flip;

  static final Path _far = Path()
    ..moveTo(0, 78)
    ..quadraticBezierTo(70, 50, 140, 70)
    ..quadraticBezierTo(210, 90, 350, 66)
    ..lineTo(350, 96)
    ..lineTo(0, 96)
    ..close();
  static final Path _near = Path()
    ..moveTo(0, 90)
    ..quadraticBezierTo(90, 68, 180, 84)
    ..quadraticBezierTo(270, 100, 350, 80)
    ..lineTo(350, 96)
    ..lineTo(0, 96)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = colours.air);
    if (flip) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..translate(0, size.height - 96)
      ..scale(size.width / 350, 1)
      ..drawPath(_far, Paint()..color = colours.far)
      ..drawPath(_near, Paint()..color = colours.near);
  }

  @override
  bool shouldRepaint(_HillsPainter old) =>
      old.colours != colours || old.flip != flip;
}

/// Dashed and empty, or a stamp that was put on a little crooked.
class _StampPlace extends StatelessWidget {
  const _StampPlace(this.stamp, {required this.line, required this.isFresh});

  final String? stamp;
  final Color line;
  final bool isFresh;

  @override
  Widget build(BuildContext context) {
    final stamp = this.stamp;
    final place = CustomPaint(
      painter: _StampPainter(
        line: stamp == null ? line : const Color(0xFFC9446E),
        isFilled: stamp != null,
      ),
      child: SizedBox(
        width: 58,
        height: 66,
        child: Center(
          child: Text(
            stamp ?? '',
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 32),
          ),
        ),
      ),
    );
    if (stamp == null) return ExcludeSemantics(child: place);
    final turned = Transform.rotate(angle: 6 * 3.14159 / 180, child: place);
    if (!isFresh || MediaQuery.disableAnimationsOf(context)) return turned;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: Motion.stamp,
      curve: Curves.easeOutBack,
      builder: (context, size, child) =>
          Transform.scale(scale: size, child: child),
      child: turned,
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.line, required this.isFilled});

  final Color line;
  final bool isFilled;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(6),
    );
    if (isFilled) canvas.drawRRect(box, Paint()..color = Colors.white);
    final edge = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outline = (Path()..addRRect(box)).computeMetrics().first;
    const dash = 6.0;
    for (var at = 0.0; at < outline.length; at += dash * 1.7) {
      canvas.drawPath(outline.extractPath(at, at + dash), edge);
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.line != line || old.isFilled != isFilled;
}

/// The update of one day: someone else's, or this person's own with what
/// everyone answered. [updates] are the same day in several plans.
class UpdateCard extends ConsumerWidget {
  const UpdateCard(this.updates, {this.onTap, this.isFresh = false, super.key});

  final List<DailyUpdate> updates;
  final VoidCallback? onTap;
  final bool isFresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final update = updates.first;
    final plans = ref.watch(plansProvider).value ?? const <Plan>[];
    final plan = plans.where((p) => p.id == update.space).firstOrNull;
    final me = ref.watch(accountProvider).value?.uid;
    final zone = update.isMine
        ? ref.watch(phoneZoneProvider)
        : ref.watch(theirClockProvider(update.space)).zone;
    // Until it is sent the sky is the one of now.
    final now = ref.watch(nowProvider);
    final sentAt = update.sentAt ?? now;
    final answers = [
      for (final one in updates)
        for (final reply in one.replies)
          if (reply.emoji != null && (update.isMine || reply.uid == me))
            (
              emoji: reply.emoji!,
              line: reply.words.isEmpty
                  ? null
                  : update.isMine
                  ? text.replyLine(
                      nameOf(plans, one.space, reply.uid),
                      reply.words,
                    )
                  : text.you(reply.words),
              at: reply.repliedAt ?? sentAt,
            ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return DayCard(
      title: update.isMine ? text.myDay : text.dayOfName(plan?.name ?? ''),
      day: update.day,
      card: update.card,
      sky: skyAt(minutesInto(dayAt(sentAt, zone), sentAt, zone)),
      stamp: answers.firstOrNull?.emoji,
      lines: [for (final answer in answers) ?answer.line],
      onTap: onTap,
      isFresh: isFresh,
    );
  }
}
