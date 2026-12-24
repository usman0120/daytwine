import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Filter {
  all({'care', 'move', 'study', 'muslim', 'reflect', 'child', 'parent'}),
  care({'care', 'move'}),
  prayer({'muslim', 'reflect'}),
  study({'study'}),
  family({'child', 'parent'});

  _Filter(this.packs);

  final Set<String> packs;
}

/// The colour of a pack, also of one that is not a file.
Color packColour(BuildContext context, WidgetRef ref, String id) =>
    RoutineColour.values
        .byName(watchPacks(context, ref)?[id]?.colour ?? 'indigo')
        .fill;

/// Ready routines (`templates`, R1).
class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});

  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    void open(String id) => context.push('/today/pack?id=$id');
    return AppPage(
      title: text.readyRoutines,
      subtitle: text.addOneWithATap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          ChipRow([
            for (final (filter, name) in [
              (_Filter.all, text.all),
              (_Filter.care, text.care),
              (_Filter.prayer, text.prayer),
              (_Filter.study, text.study),
              (_Filter.family, text.family),
            ])
              (
                label: name,
                selected: filter == _filter,
                onTap: () => setState(() => _filter = filter),
              ),
          ]),
          RowGroup([
            for (final pack in packList(text))
              if (_filter.packs.contains(pack.id))
                RowEntry(
                  dot: packColour(context, ref, pack.id),
                  title: pack.name,
                  detail: pack.detail,
                  // Prayer times come in the next part.
                  onTap: pack.id == 'muslim' ? null : () => open(pack.id),
                ),
          ]),
          SectionTitle(text.forASeason),
          RowGroup([
            RowEntry(
              dot: RoutineColour.indigo.fill,
              title: text.ramadan,
              detail: text.fastingTaraweehQuran,
            ),
            RowEntry(
              dot: RoutineColour.plum.fill,
              title: text.examWeeks,
              detail: text.revisionBlocksSleepBreaks,
              onTap: () => open('exam'),
            ),
          ]),
        ],
      ),
    );
  }
}
