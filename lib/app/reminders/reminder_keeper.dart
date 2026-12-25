import 'dart:async';

import 'package:daytwine/app/day_widget_work.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_sync.dart';
import 'package:daytwine/app/reminders/reminder_work.dart';
import 'package:daytwine/app/router.dart';
import 'package:daytwine/data/reminder_store.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the alarms right while the app is open, and opens the right page
/// when a reminder is tapped.
class ReminderKeeper extends ConsumerStatefulWidget {
  const ReminderKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderKeeper> createState() => _ReminderKeeperState();
}

class _ReminderKeeperState extends ConsumerState<ReminderKeeper> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<void> _changes;
  late final StreamSubscription<AlarmTap> _taps;
  Timer? _soon;
  Timer? _look;
  (String, bool)? _speech;
  int? _version;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _watchOthers();
        _planSoon();
      },
      onPause: () => _look?.cancel(),
    );
    _changes = reminderChanges(ref.read(databaseProvider))
        .listen((_) => _planSoon());
    _taps = ref.read(alarmsProvider).taps.listen(_open);
    _watchOthers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final speech = (
      Localizations.localeOf(context).languageCode,
      MediaQuery.alwaysUse24HourFormatOf(context),
    );
    if (speech == _speech) return;
    _speech = speech;
    unawaited(_speak(speech));
  }

  Future<void> _speak((String, bool) speech) async {
    final sync = ref.read(reminderSyncProvider);
    await sync.speak(speech.$1, use24Hours: speech.$2);
    if (!mounted) return;
    // After "Force stop" Android has forgotten every alarm.
    await sync.run(fresh: !_opened);
    if (!mounted) return;
    await ref.read(dayWidgetWorkProvider).run();
    if (!mounted || _opened) return;
    _opened = true;
    await ref.read(alarmsProvider).startDailyJob();
    if (!mounted) return;
    final payload = await ref.read(alarmsProvider).openedBy();
    if (payload != null && mounted) {
      await _open((button: null, payload: payload));
    }
  }

  /// Several changes in a row need one new plan.
  void _planSoon() {
    _soon?.cancel();
    _soon = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      unawaited(ref.read(reminderSyncProvider).run());
      unawaited(ref.read(dayWidgetWorkProvider).run());
    });
  }

  /// A button under a reminder writes from outside. Drift cannot see that, so
  /// ask the file whether someone else changed it.
  void _watchOthers() {
    _look?.cancel();
    unawaited(_lookOnce());
    _look = Timer.periodic(
      const Duration(seconds: 3),
      (_) => unawaited(_lookOnce()),
    );
  }

  Future<void> _lookOnce() async {
    final db = ref.read(databaseProvider);
    final version = await databaseVersion(db);
    if (!mounted) return;
    if (_version != null && version != _version) {
      db.markTablesUpdated(db.allTables);
    }
    _version = version;
  }

  Future<void> _open(AlarmTap tap) async {
    if (tap.button case final button? when button != AlarmButton.start) {
      await ref.read(reminderWorkProvider).press(button, tap.payload);
      return;
    }
    final target = targetOfPayload(tap.payload);
    if (target == null || !mounted) return;
    ref
        .read(routerProvider)
        .go(await ref.read(reminderWorkProvider).pageOf(target));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_changes.cancel());
    unawaited(_taps.cancel());
    _soon?.cancel();
    _look?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
