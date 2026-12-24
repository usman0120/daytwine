import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The pause of today. Null stands for everything.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final pauseProvider = StreamProvider.autoDispose.family<ActivePause?, String?>(
  (ref, routineId) => ref
      .watch(pauseStoreProvider)
      .watch(ref.watch(todayProvider), routineId: routineId),
);

/// Until when it lasts, such as "Paused until 29 January".
String pauseText(AppText text, ActivePause pause) => switch (pause.to) {
  null => text.pausedUntilYouReturn,
  final to => text.pausedUntil(dateText(text, to, withYear: false)),
};

/// Rest from everything, or from one routine (`pause`, R8).
Future<void> showPauseSheet(BuildContext context, {String? routineId}) =>
    showAppSheet<void>(
      context,
      title: AppText.of(context).pause,
      builder: (_) => _PauseSheet(routineId),
    );

class _PauseSheet extends ConsumerStatefulWidget {
  const _PauseSheet(this.routineId);

  final String? routineId;

  @override
  ConsumerState<_PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends ConsumerState<_PauseSheet> {
  PauseReason _reason = PauseReason.travel;

  /// Zero is until the person returns.
  int _days = 3;

  Future<void> _then(Future<void> Function() save, String message) async {
    await save();
    if (!mounted) return;
    showNotice(context, message);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final store = ref.watch(pauseStoreProvider);
    final today = ref.watch(todayProvider);
    final now = ref.watch(pauseProvider(widget.routineId));
    // The choices would only flash up before a running pause.
    if (now.isLoading) return const SizedBox(height: 120);
    final paused = now.value;
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Text(text.pausedDaysAreNeutralTheyNeverCount, style: quiet),
        if (paused != null) ...[
          Text(
            pauseText(text, paused),
            style: context.sizes.routine.copyWith(color: context.palette.text),
          ),
          FilledWideButton(
            label: text.endThePause,
            onTap: () => _then(
              () => store.end(today: today, routineId: widget.routineId),
              text.welcomeBackTodayCounts,
            ),
          ),
        ] else ...[
          ChipRow([
            for (final (reason, label) in [
              (PauseReason.travel, text.travel),
              (PauseReason.illness, text.illness),
              (PauseReason.rest, text.aBreak),
            ])
              (
                label: label,
                selected: reason == _reason,
                onTap: () => setState(() => _reason = reason),
              ),
          ]),
          SegmentRow<int>(
            choices: [
              (3, text.countDays(3)),
              (7, text.oneWeek),
              (0, text.untilIReturn),
            ],
            selected: _days,
            onSelect: (days) => setState(() => _days = days),
          ),
          FilledWideButton(
            label: text.pause,
            onTap: () => _then(
              () => store.start(
                today: today,
                reason: _reason,
                days: _days == 0 ? null : _days,
                routineId: widget.routineId,
              ),
              text.pausedComeBackWhenYouAreReady,
            ),
          ),
        ],
      ],
    );
  }
}
