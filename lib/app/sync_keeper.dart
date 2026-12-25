import 'dart:async';

import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Decides when to sync while the app is open. A guest has nothing to sync.
class SyncKeeper extends ConsumerStatefulWidget {
  const SyncKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SyncKeeper> createState() => _SyncKeeperState();
}

class _SyncKeeperState extends ConsumerState<SyncKeeper> {
  /// Several taps in a row go out together, which keeps the cost down.
  static const _calm = Duration(seconds: 20);
  static const _again = Duration(minutes: 1);
  static const _old = Duration(hours: 1);

  late final AppLifecycleListener _lifecycle;
  late final Alarms _alarms;
  Timer? _send;
  bool _isOn = false;

  @override
  void initState() {
    super.initState();
    _alarms = ref.read(alarmsProvider);
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_look()),
      onPause: () => unawaited(_leave()),
    );
    ref
      ..listenManual(accountProvider, (_, next) {
        if (next.hasValue) unawaited(_setOn(next.value));
      }, fireImmediately: true)
      ..listenManual(zoneNameProvider, (_, _) => unawaited(_keepZone()))
      ..listenManual(
        syncStateProvider.select((s) => s.value?.isWaiting ?? false),
        (_, isWaiting) {
          if (isWaiting) _sendSoon(_calm);
        },
        fireImmediately: true,
      );
  }

  @override
  void dispose() {
    _send?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _setOn(Account? account) async {
    final isOn = account != null && account.isSyncOn;
    if (isOn == _isOn) return;
    _isOn = isOn;
    if (!isOn) _send?.cancel();
    await _alarms.setSyncJob(isOn: isOn);
    if (!isOn) return;
    await _keepZone();
    await _look();
  }

  /// Others see the clock where this person is (S5).
  Future<void> _keepZone() async {
    final zone = ref.read(zoneNameProvider).value;
    if (!_isOn || zone == null) return;
    await ref.read(peopleStoreProvider).keepZone(zone);
  }

  void _sendSoon(Duration wait) {
    if (!_isOn || (_send?.isActive ?? false)) return;
    _send = Timer(wait, () => unawaited(_sendNow()));
  }

  Future<void> _sendNow() async {
    if (!mounted || !_isOn) return;
    final outcome = await ref.read(syncProvider).run(pull: false);
    if (!mounted) return;
    final state = ref.read(syncStateProvider).value;
    if (state == null || !state.isWaiting) return;
    // More came in meanwhile, or there is no connection.
    if (outcome == SyncOutcome.offline) _sendSoon(_again);
    if (outcome == SyncOutcome.done && state.refused == 0) _sendSoon(_calm);
  }

  /// Reads what changed elsewhere, but not on every glance at the app.
  Future<void> _look() async {
    if (!_isOn || !mounted) return;
    final now = ref.read(clockProvider).nowUtc();
    final sync = ref.read(syncProvider);
    final last = (await ref.read(syncStateProvider.future)).at;
    if (last == null || now.difference(last) > _old) await sync.run();
  }

  Future<void> _leave() async {
    if (!_isOn || !(ref.read(syncStateProvider).value?.isWaiting ?? false)) {
      return;
    }
    // Android may stop the app at any moment, so its own job stands by.
    await _alarms.sendWhenOnline();
    await _sendNow();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
