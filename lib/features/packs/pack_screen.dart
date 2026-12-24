import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The routines of one pack, each of which can be left out (`pack`, R1).
class PackScreen extends ConsumerStatefulWidget {
  const PackScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends ConsumerState<PackScreen> {
  /// What the person changed. The rest is ticked, unless they do it already.
  final _changed = <String, bool>{};
  bool _saving = false;

  Future<void> _add(List<PackRoutine> chosen) async {
    setState(() => _saving = true);
    await ref
        .read(routineStoreProvider)
        .addFromPack(chosen, today: ref.read(todayProvider));
    if (!mounted) return;
    showNotice(context, AppText.of(context).addedToYourDay);
    // Without a city the five prayers have only rough times.
    if (chosen.any((r) => r.slots.any((s) => s is PrayerTied)) &&
        ref.read(prayerSettingsProvider).city == null) {
      context.go('/today');
      unawaited(context.push('/settings/prayset'));
    } else {
      context.go('/today');
    }
  }

  Future<void> _turnOff() async {
    setState(() => _saving = true);
    final text = AppText.of(context);
    final undo = await ref
        .read(routineStoreProvider)
        .archivePrayers(today: ref.read(todayProvider));
    if (!mounted) return;
    showNotice(
      context,
      text.prayersAreOff,
      action: (label: text.undo, onTap: () => unawaited(undo())),
    );
    context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final pack = watchPacks(context, ref)?[widget.id];
    final used = ref.watch(usedPackKeysProvider).value;
    final about = packList(text).where((p) => p.id == widget.id).firstOrNull;
    final title = about?.name ?? text.examWeeks;
    final detail = about?.detail ?? text.revisionBlocksSleepBreaks;
    if (pack == null || used == null) {
      return AppPage(
        title: title,
        subtitle: detail,
        child: const SizedBox.shrink(),
      );
    }
    bool isOn(PackRoutine r) => _changed[r.key] ?? !used.contains(r.key);
    final chosen = pack.routines.where(isOn).toList();
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    return AppPage(
      title: title,
      subtitle: detail,
      buttons: [
        FilledWideButton(
          label: text.addToMyDay,
          onTap: chosen.isEmpty || _saving ? null : () => _add(chosen),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            for (final routine in pack.routines)
              RowEntry.check(
                dot: RoutineColour.values.byName(routine.colour).fill,
                title: routine.title,
                detail: routine.detail,
                isOn: isOn(routine),
                onTap: () =>
                    setState(() => _changed[routine.key] = !isOn(routine)),
              ),
          ]),
          if (widget.id == 'muslim' &&
              (ref.watch(prayerPackProvider).value ?? false))
            OutlineWideButton(
              label: text.turnPrayersOff,
              onTap: _saving ? null : _turnOff,
            ),
          Text(text.youCanChangeEveryTargetAndTime, style: quiet),
          if (pack.routines.any((r) => used.contains(r.key)))
            Text(text.exceptWhatYouHave, style: quiet),
        ],
      ),
    );
  }
}
