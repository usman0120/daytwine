import 'dart:async';

import 'package:daytwine/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the app looks after once a day: new milestones (J3) and the recap of
/// a week that has ended (J4).
class DayKeeper extends ConsumerStatefulWidget {
  const DayKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DayKeeper> createState() => _DayKeeperState();
}

class _DayKeeperState extends ConsumerState<DayKeeper> {
  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(todayProvider, (_, _) => unawaited(_newDay()))
      ..listenManual(firstWeekdayProvider, (_, _) => unawaited(_newDay()));
    // The first picture comes first.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_newDay()));
  }

  Future<void> _newDay() async {
    if (!mounted) return;
    final today = ref.read(todayProvider);
    final milestones = ref.read(milestoneStoreProvider);
    await ref
        .read(inboxStoreProvider)
        .newDay(today: today, firstWeekday: ref.read(firstWeekdayProvider));
    await milestones.refresh(today: today);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
