import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _readex = 'Readex Pro';
const _noto = 'Noto Sans Arabic';

/// The two fonts are files, not packages, so Flutter does not know them.
Stream<LicenseEntry> _fontLicences() async* {
  for (final (name, file) in [
    (_readex, 'ReadexPro-OFL'),
    (_noto, 'NotoSansArabic-OFL'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      name,
    ], await rootBundle.loadString('assets/fonts/$file.txt'));
  }
}

/// Every package with its licences, by name.
final licencesProvider = FutureProvider<Map<String, List<LicenseEntry>>>((
  ref,
) async {
  final byName = <String, List<LicenseEntry>>{};
  Future<void> read(Stream<LicenseEntry> entries) => entries.forEach((entry) {
    for (final name in entry.packages) {
      (byName[name] ??= []).add(entry);
    }
  });
  await read(LicenseRegistry.licenses);
  await read(_fontLicences());
  final names = byName.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return {for (final name in names) name: byName[name]!};
});

/// What the app is built with (`lic`).
class LicencesScreen extends ConsumerWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final names = ref.watch(licencesProvider).value?.keys ?? const <String>[];
    RowEntry row(String name, {String? detail}) => RowEntry(
      title: name,
      detail: detail,
      onTap: () => context.push(
        Uri(
          path: '/settings/lictext',
          queryParameters: {'name': name},
        ).toString(),
      ),
    );
    return AppPage(
      title: text.openSourceLicences,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            for (final name in const [_readex, _noto])
              row(name, detail: text.silOpenFontLicense),
          ]),
          RowGroup([
            for (final name in names)
              if (name != _readex && name != _noto) row(name),
          ]),
        ],
      ),
    );
  }
}

/// The full text for one package.
class LicenceScreen extends ConsumerWidget {
  const LicenceScreen(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(licencesProvider).value?[name] ?? const [];
    return AppPage(
      title: name,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            for (final entry in entries)
              for (final paragraph in entry.paragraphs)
                Text(
                  paragraph.text,
                  locale: const Locale('en'),
                  style: context.sizes.detail.copyWith(
                    color: context.palette.quiet,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
