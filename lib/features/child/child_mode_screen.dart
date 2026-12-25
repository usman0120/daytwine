import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/step_picture.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/features/child/child_day.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One big picture at a time and nothing else to tap (`child`, S10).
///
/// It also comes back when the app was closed meanwhile. Only a grown-up
/// leaves it.
class ChildModeScreen extends ConsumerStatefulWidget {
  const ChildModeScreen({super.key});

  @override
  ConsumerState<ChildModeScreen> createState() => _ChildModeScreenState();
}

class _ChildModeScreenState extends ConsumerState<ChildModeScreen> {
  /// Main buttons here are for small hands.
  static const double _tall = 72;

  bool _busy = false;

  Future<void> _done(ChildDay day, ChildStep step) async {
    setState(() => _busy = true);
    await ref.read(dayLogProvider).add(step.row.key, [
      NewLog.done(step: step.id, waitsForParent: day.plan.confirms),
    ]);
    // The next picture must not take a second tap meant for this one.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _leave() async {
    if (_busy) return;
    final text = AppText.of(context);
    final router = GoRouter.of(context);
    final lock = ref.read(phoneLockProvider);
    final id = ref.read(childModeProvider);
    setState(() => _busy = true);
    final isGrownUp =
        !await lock.isSet() || await lock.ask(text.showYouAreAGrownUp);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!isGrownUp || id == null) return;
    if ((ref.read(childDayProvider(id))?.waiting ?? 0) > 0) {
      await ref
          .read(inboxStoreProvider)
          .renew('confirm/$id', InboxKind.confirm, spaceId: id, ref: id);
    }
    await ref.read(childModeProvider.notifier).change(null);
    router.go('/people');
    unawaited(router.push('/people/childhome?id=$id'));
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final id = ref.watch(childModeProvider);
    final day = id == null ? null : ref.watch(childDayProvider(id));
    final minute = id == null ? 0 : ref.watch(theirClockProvider(id)).minute;
    final steps = day?.at(minute) ?? const <ChildStep>[];
    final next = steps.indexWhere((step) => !step.isDone);
    final step = next < 0 ? null : steps[next];
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: day == null
                      ? const SizedBox.shrink()
                      : SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 24, bottom: 20),
                          child: Column(
                            spacing: 22,
                            children: [
                              StepBars([for (final s in steps) s.isDone]),
                              if (step == null)
                                const StepPicture.star()
                              else
                                StepPicture(
                                  step.id ?? '',
                                  number: next + 1,
                                  colour: colourOf(step.row.routine),
                                ),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  step?.title ?? text.greatJob(day.plan.name),
                                  textAlign: TextAlign.center,
                                  style: sizes.stepName.copyWith(
                                    color: palette.text,
                                  ),
                                ),
                              ),
                              if (step != null)
                                Text(
                                  day.plan.name,
                                  textAlign: TextAlign.center,
                                  style: sizes.body.copyWith(
                                    color: palette.quiet,
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
                if (step != null && day != null)
                  _BigButton(
                    label: text.done2,
                    height: _tall,
                    onTap: _busy ? null : () => unawaited(_done(day, step)),
                  ),
                const SizedBox(height: 14),
                _HoldButton(
                  label: text.holdForAGrownUp,
                  onHeld: () => unawaited(_leave()),
                  onTap: () => showNotice(context, text.keepHolding),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.label,
    required this.height,
    required this.onTap,
  });

  final String label;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: palette.primary,
        borderRadius: BorderRadius.circular(Sizes.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Center(
              heightFactor: 1,
              child: Text(
                label,
                style: context.sizes.section.copyWith(color: palette.onPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// It needs a second and a half, so a child does not leave by accident.
class _HoldButton extends StatelessWidget {
  const _HoldButton({
    required this.label,
    required this.onHeld,
    required this.onTap,
  });

  final String label;
  final VoidCallback onHeld;
  final VoidCallback onTap;

  static const _time = Duration(milliseconds: 1500);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    onLongPress: onHeld,
    child: RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(duration: _time),
              (recognizer) => recognizer.onLongPress = onHeld,
            ),
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (recognizer) => recognizer.onTap = onTap,
            ),
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Center(
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.sizes.button.copyWith(
              color: context.palette.primary,
            ),
          ),
        ),
      ),
    ),
  );
}
