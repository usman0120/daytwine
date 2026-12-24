import 'dart:async';

import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Five common questions and a way to write (`helps`).
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final canWrite = ref.watch(appFactsProvider).supportEmail.isNotEmpty;
    return AppPage(
      title: text.helpAndSupport,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.commonQuestions),
          for (final (i, (question, answer)) in [
            (
              text.whyDidAReminderComeLate,
              text.somePhonesStopAppsToSaveBattery,
            ),
            (
              text.doesItWorkWithoutInternet,
              text.yesLoggingRemindersAndHistoryWorkOffline,
            ),
            (text.canSomeoneSeeMyPrayers, text.noUnlessYouAddThemToA),
            (text.howDoIFixAPastDay, text.openCalendarChooseWeekAndTapThe),
            (text.whatHappensIfIChangePhones, text.signInOnTheNewPhoneOr),
          ].indexed)
            Semantics(
              expanded: _open == i,
              child: RowGroup([
                RowEntry(
                  title: question,
                  detail: _open == i ? answer : null,
                  onTap: () => setState(() => _open = _open == i ? null : i),
                ),
              ]),
            ),
          SectionTitle(text.contact),
          RowGroup([
            RowEntry(
              icon: AppIcon.edit,
              title: text.writeToUs,
              detail: text.weAnswerByEmail,
              onTap: canWrite ? () => context.push('/settings/report') : null,
            ),
            RowEntry(
              icon: AppIcon.star,
              title: text.suggestAFeatureOrLanguage,
              onTap: canWrite ? () => context.push('/settings/report') : null,
            ),
          ]),
        ],
      ),
    );
  }
}

/// Writes the first words of an email and opens the email app (`report`).
class WriteToUsScreen extends ConsumerStatefulWidget {
  const WriteToUsScreen({super.key});

  @override
  ConsumerState<WriteToUsScreen> createState() => _WriteToUsScreenState();
}

class _WriteToUsScreenState extends ConsumerState<WriteToUsScreen> {
  final _words = TextEditingController();
  int _topic = 0;
  bool _withPhone = true;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _send(String topic) async {
    final text = AppText.of(context);
    final phone = ref.read(phoneProvider);
    final body = [
      _words.text.trim(),
      if (_withPhone) 'Daytwine $appVersion, ${await phone.model()}',
    ].join('\n\n');
    // Not `queryParameters`, which writes a space as a plus sign.
    final opened = await phone.openLink(
      Uri.parse(
        'mailto:${ref.read(appFactsProvider).supportEmail}'
        '?subject=${Uri.encodeComponent(text.mailSubject(topic))}'
        '&body=${Uri.encodeComponent(body)}',
      ),
    );
    if (!mounted) return;
    if (opened) {
      context.pop();
    } else {
      showNotice(context, text.noEmailApp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final topics = [text.problem, text.question, text.idea, text.language];
    return AppPage(
      title: text.writeToUs,
      buttons: [
        FilledWideButton(
          label: text.send,
          onTap: _words.text.trim().isEmpty
              ? null
              : () => unawaited(_send(topics[_topic])),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          ChipRow([
            for (final (i, topic) in topics.indexed)
              (
                label: topic,
                selected: i == _topic,
                onTap: () => setState(() => _topic = i),
              ),
          ]),
          AppField(
            label: text.whatHappened,
            controller: _words,
            hint: text.tellUsInAFewWords,
            maxLength: 1000,
            lines: null,
            onChanged: (_) => setState(() {}),
          ),
          RowGroup([
            RowEntry.check(
              title: text.addPhoneDetails,
              detail: text.phoneModelAndAppVersionOnly,
              isOn: _withPhone,
              onTap: () => setState(() => _withPhone = !_withPhone),
            ),
          ]),
          NoteBox(
            icon: AppIcon.lock,
            text: text.doNotSendPasswordsOrPrivateNotes,
          ),
        ],
      ),
    );
  }
}
