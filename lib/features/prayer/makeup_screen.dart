import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/progress_card.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/makeup.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/features/routine/number_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final StreamProvider<Map<Prayer, MakeupBalance>> makeupProvider =
    StreamProvider.autoDispose<Map<Prayer, MakeupBalance>>(
      (ref) =>
          ref.watch(makeupStoreProvider).watch(today: ref.watch(todayProvider)),
    );

/// How many prayers are left to make up. Null while they are counted.
final Provider<int?> makeupLeftProvider = Provider.autoDispose<int?>(
  (ref) => ref
      .watch(makeupProvider)
      .value
      ?.values
      .fold<int>(0, (sum, balance) => sum + balance.left),
);

/// Missed prayers with a count for each (`makeup`, H5).
class MakeupScreen extends ConsumerWidget {
  const MakeupScreen({super.key});

  Future<void> _logOne(
    BuildContext context,
    WidgetRef ref,
    Prayer prayer,
  ) async {
    final text = AppText.of(context);
    final undo = await ref
        .read(makeupStoreProvider)
        .logOne(prayer, today: ref.read(todayProvider));
    if (!context.mounted) return;
    showNotice(
      context,
      text.makeupLogged(prayerName(text, prayer)),
      action: (label: text.undo, onTap: () => unawaited(undo())),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final balances = ref.watch(makeupProvider).value;
    final pace = ref.watch(prayerSettingsProvider.select((s) => s.makeupPace));
    // Without its routine there is nothing to log it on.
    final isOn = ref.watch(prayerPackProvider).value ?? false;
    final all = (balances?.values ?? const <MakeupBalance>[]).fold(
      MakeupBalance.none,
      (sum, balance) => sum + balance,
    );
    return AppPage(
      title: text.makeUpPrayers,
      subtitle: text.atYourOwnPace,
      child: balances == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                RowGroup([
                  for (final MapEntry(key: prayer, value: balance)
                      in balances.entries)
                    RowEntry(
                      dot: RoutineColour.indigo.fill,
                      title: prayerName(text, prayer),
                      detail: text.left('${balance.left}'),
                      value: text.logOne,
                      isInfo: true,
                      onTap: isOn && balance.left > 0
                          ? () => _logOne(context, ref, prayer)
                          : null,
                    ),
                ]),
                ProgressCard(
                  title: pace == 1 ? text.oneADay : text.perDay(pace),
                  value: all.left == 0
                      ? text.nothingToMakeUp
                      : text.countDays(makeupDays(all.left, pace)),
                  detail: text.aPaceYouChoseChangeItAny,
                  part: all.madeUp + all.left == 0
                      ? 0
                      : all.madeUp / (all.madeUp + all.left),
                  colour: RoutineColour.indigo.fill,
                  onTap: () => unawaited(_showPaceSheet(context, pace)),
                ),
                RowGroup([
                  RowEntry(
                    icon: AppIcon.edit,
                    title: text.setStartingNumbers,
                    detail: text.anEstimateIsFine,
                    onTap: () => unawaited(
                      showAppSheet<void>(
                        context,
                        title: text.howManyAreLeft,
                        builder: (_) => _NumbersSheet(balances),
                      ),
                    ),
                  ),
                ]),
                NoteBox(
                  icon: AppIcon.info,
                  text: text.makingUpAPrayerNeverChangesThe,
                ),
              ],
            ),
    );
  }
}

Future<void> _showPaceSheet(BuildContext context, int pace) {
  var chosen = pace.toDouble();
  return showAppSheet<void>(
    context,
    title: AppText.of(context).howManyADay,
    builder: (_) => Consumer(
      builder: (context, ref, _) => StatefulBuilder(
        builder: (context, redraw) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            NumberBox(
              label: AppText.of(context).makeUpPrayers,
              value: chosen,
              max: PrayerSettings.maxPace.toDouble(),
              onChanged: (value) => redraw(() => chosen = value),
            ),
            FilledWideButton(
              label: AppText.of(context).save,
              onTap: chosen < 1
                  ? null
                  : () async {
                      await ref
                          .read(prayerStoreProvider)
                          .change(
                            (s) => s.copyWith(makeupPace: chosen.floor()),
                          );
                      if (context.mounted) Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    ),
  );
}

/// How many the person thinks are left, for each prayer.
class _NumbersSheet extends ConsumerStatefulWidget {
  const _NumbersSheet(this.balances);

  final Map<Prayer, MakeupBalance> balances;

  @override
  ConsumerState<_NumbersSheet> createState() => _NumbersSheetState();
}

class _NumbersSheetState extends ConsumerState<_NumbersSheet> {
  late final Map<Prayer, TextEditingController> _numbers = {
    for (final MapEntry(:key, :value) in widget.balances.entries)
      key: TextEditingController(text: '${value.left}'),
  };

  @override
  void dispose() {
    for (final number in _numbers.values) {
      number.dispose();
    }
    super.dispose();
  }

  /// Null while one of them is not a number. An empty box is none.
  Map<Prayer, int>? get _typed {
    final typed = <Prayer, int>{};
    for (final MapEntry(key: prayer, value: box) in _numbers.entries) {
      final words = box.text.trim();
      final number = words.isEmpty ? 0 : int.tryParse(words);
      if (number == null || number < 0) return null;
      // One that was not changed keeps its own count.
      if (number != widget.balances[prayer]!.left) typed[prayer] = number;
    }
    return typed;
  }

  Future<void> _save(Map<Prayer, int> typed) async {
    await ref
        .read(makeupStoreProvider)
        .setLeft(typed, today: ref.read(todayProvider));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final typed = _typed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        for (final MapEntry(key: prayer, value: box) in _numbers.entries)
          AppField(
            label: prayerName(text, prayer),
            controller: box,
            maxLength: 5,
            numeric: true,
            onChanged: (_) => setState(() {}),
          ),
        FilledWideButton(
          label: text.save,
          onTap: typed == null ? null : () => _save(typed),
        ),
      ],
    );
  }
}
