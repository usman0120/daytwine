import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/settings/account_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The fourth tab: one list in four groups (`settings`).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final settings = ref.watch(currentSettingsProvider);
    final account = ref.watch(accountProvider).value;
    final watchers = {
      for (final plan
          in ref.watch(plansProvider).value?.readers ?? const <Plan>[])
        for (final helper in plan.helpers) helper.uid,
    }.length;
    final isSignedOut = ref.watch(
      syncStateProvider.select((s) => s.value?.isSignedOut ?? false),
    );
    VoidCallback open(String page) =>
        () => context.push('/settings/$page');
    return TabPage(
      title: text.settings,
      children: [
        RowGroup([
          if (account == null)
            RowEntry(
              icon: AppIcon.person,
              title: text.youUseItAsAGuest,
              detail: text.onlyOnThisPhone,
              onTap: () => context.push('/start/signin'),
            )
          else
            RowEntry(
              icon: AppIcon.person,
              title: account.name.isEmpty ? account.email : account.name,
              detail: signedInText(text, ref, account),
              onTap: isSignedOut
                  ? () => context.push('/start/signin?again=1')
                  : open('profile'),
            ),
        ]),
        SectionTitle(text.app),
        RowGroup([
          RowEntry(
            icon: AppIcon.contrast,
            title: text.appearance,
            detail: text.themeColourTextSize,
            value: switch (settings.theme) {
              ThemeChoice.light => text.light,
              ThemeChoice.dark => text.dark,
              ThemeChoice.system => text.sameAsPhone,
            },
            onTap: open('looks'),
          ),
          RowEntry(
            icon: AppIcon.globe,
            title: text.languageAndRegion,
            detail: text.languageDatesTimeZone,
            value: text.localeName == 'ur'
                ? text.languageUrdu
                : text.languageEnglish,
            onTap: open('langs'),
          ),
          RowEntry(
            icon: AppIcon.bell,
            title: text.reminders,
            detail: text.soundQuietHoursCheck,
            onTap: open('rems'),
          ),
          RowEntry(
            icon: AppIcon.moon,
            title: text.prayerAndHijri,
            detail: text.timesMethodRamadan,
            onTap: open('prays'),
          ),
        ]),
        SectionTitle(text.sharingAndPrivacy),
        RowGroup([
          RowEntry(
            icon: AppIcon.send,
            title: text.dailyUpdates,
            detail: text.sendYourDayByHandOrBy,
            onTap: () => context.push('/updates/auto'),
          ),
          RowEntry(
            icon: AppIcon.people,
            title: text.whoCanSeeMyDay,
            value: watchers == 0 ? text.nobody : text.countPeople(watchers),
            onTap: () => context.push('/people/safe'),
          ),
          RowEntry(
            icon: AppIcon.lock,
            title: text.privacyAndSecurity,
            detail: text.appLockHiddenReminders,
            onTap: open('privs'),
          ),
          RowEntry(
            icon: AppIcon.download,
            title: text.dataAndBackup,
            detail: text.exportRestoreDelete,
            onTap: open('datas'),
          ),
        ]),
        SectionTitle(text.helpAndLegal),
        RowGroup([
          RowEntry(
            icon: AppIcon.help,
            title: text.helpAndSupport,
            detail: text.questionsContactUs,
            onTap: open('helps'),
          ),
          RowEntry(
            icon: AppIcon.info,
            title: text.aboutDaytwine,
            detail: text.versionWhatIsNew,
            onTap: open('about'),
          ),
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
        ]),
      ],
    );
  }
}
