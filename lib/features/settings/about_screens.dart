import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The version, the website and the legal pages (`about`).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final facts = ref.watch(appFactsProvider);
    VoidCallback open(String page) =>
        () => context.push('/settings/$page');
    VoidCallback? visit(String link) => link.isEmpty
        ? null
        : () async {
            final opened = await ref
                .read(phoneProvider)
                .openLink(Uri.parse(link));
            if (!opened && context.mounted) {
              showNotice(context, text.couldNotOpenLink);
            }
          };
    return AppPage(
      title: text.aboutDaytwine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Text(
            text.keepYourDayHelpSomeoneKeepTheirs,
            style: context.sizes.screenTitle.copyWith(
              color: context.palette.text,
            ),
          ),
          RowGroup([
            RowEntry(
              icon: AppIcon.info,
              title: text.version,
              value: appVersion,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.star,
              title: text.whatIsNew,
              onTap: open('newv'),
            ),
            RowEntry(
              icon: AppIcon.globe,
              title: text.website,
              onTap: visit(facts.website),
            ),
            RowEntry(
              icon: AppIcon.heart,
              title: text.rateTheApp,
              onTap: visit(facts.store),
            ),
          ]),
          SectionTitle(text.legal),
          RowGroup([
            RowEntry(
              icon: AppIcon.document,
              title: text.privacyPolicy,
              onTap: open('legalp'),
            ),
            RowEntry(
              icon: AppIcon.document,
              title: text.termsOfUse,
              onTap: open('terms'),
            ),
            RowEntry(
              icon: AppIcon.info,
              title: text.healthNotice,
              onTap: open('health'),
            ),
            RowEntry(
              icon: AppIcon.document,
              title: text.openSourceLicences,
              onTap: open('lic'),
            ),
          ]),
        ],
      ),
    );
  }
}

/// What came with this version (`newv`).
class WhatIsNewScreen extends StatelessWidget {
  const WhatIsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return AppPage(
      title: text.whatIsNew,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.versionNumber(appVersion)),
          RowGroup([
            RowEntry(
              icon: AppIcon.heart,
              title: text.dailyUpdates,
              detail: text.sendYourDayAndGetAStamp,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.people,
              title: text.plansForPeopleYouLove,
              detail: text.theyAcceptTheyStayInControl,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.download,
              title: text.worksOffline,
              detail: text.everythingImportantWithoutInternet,
              isInfo: true,
            ),
          ]),
        ],
      ),
    );
  }
}
