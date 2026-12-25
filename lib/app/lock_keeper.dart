import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Covers the app until the phone's own lock was opened.
class LockKeeper extends ConsumerStatefulWidget {
  const LockKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LockKeeper> createState() => _LockKeeperState();
}

class _LockKeeperState extends ConsumerState<LockKeeper> {
  /// A look at another app does not lock it.
  static const _away = Duration(minutes: 1);

  late final AppLifecycleListener _lifecycle;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => _leftAt = ref.read(clockProvider).nowUtc(),
      onResume: _back,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(appLockProvider).isOn) {
        unawaited(ref.read(phoneLockProvider).hideContent(isOn: true));
      }
      _ask();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _back() {
    final left = _leftAt;
    _leftAt = null;
    if (left == null) return;
    if (ref.read(clockProvider).nowUtc().difference(left).abs() >= _away) {
      ref.read(appLockProvider.notifier).lock();
      _ask();
    }
  }

  void _ask() => unawaited(
    ref
        .read(appLockProvider.notifier)
        .unlock(AppText.of(context).unlockDaytwine),
  );

  @override
  Widget build(BuildContext context) {
    final isLocked =
        ref.watch(appLockProvider).isLocked &&
        ref.watch(childModeProvider) == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        // It stays as it was, but nobody can see, hear or reach it.
        Visibility(
          visible: !isLocked,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: ExcludeFocus(
            excluding: isLocked,
            child: IgnorePointer(ignoring: isLocked, child: widget.child),
          ),
        ),
        if (isLocked) _LockPage(onUnlock: _ask),
      ],
    );
  }
}

class _LockPage extends StatelessWidget {
  const _LockPage({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    return Material(
      color: palette.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: 16,
                      children: [
                        AppIconView(
                          AppIcon.lock,
                          size: 48,
                          colour: palette.primary,
                        ),
                        Text(
                          text.daytwineIsLocked,
                          textAlign: TextAlign.center,
                          style: context.sizes.screenTitle.copyWith(
                            color: palette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FilledWideButton(label: text.unlock, onTap: onUnlock),
            ],
          ),
        ),
      ),
    );
  }
}
