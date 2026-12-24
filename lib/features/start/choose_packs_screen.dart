import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:daytwine/features/packs/templates_screen.dart';
import 'package:daytwine/features/start/first_use.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What the person wants to keep up (`packs`). None is needed to go on.
class ChoosePacksScreen extends ConsumerWidget {
  const ChoosePacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final picked = ref.watch(pickedPacksProvider);
    return AppPage(
      title: text.whatDoYouWantToKeepUp,
      subtitle: text.pickOneOrTwoYouCanAdd,
      buttons: [
        FilledWideButton(
          label: text.continueLabel,
          onTap: () => context.push(
            picked.contains('muslim') ? '/start/prayset' : '/start/remask',
          ),
        ),
      ],
      child: RowGroup([
        for (final pack in packList(text))
          RowEntry.check(
            dot: packColour(context, ref, pack.id),
            title: pack.name,
            detail: pack.detail,
            isOn: picked.contains(pack.id),
            onTap: () => ref.read(pickedPacksProvider.notifier).toggle(pack.id),
          ),
      ]),
    );
  }
}
