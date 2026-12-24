import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/features/settings/export.dart';
import 'package:daytwine/features/start/sign_in_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _Big extends StatelessWidget {
  const _Big(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      words,
      style: context.sizes.bigSentence.copyWith(color: context.palette.text),
    ),
  );
}

/// What will be deleted (`del1`).
class DeleteAccountScreen extends ConsumerWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    RowEntry gone(AppIcon icon, String title) =>
        RowEntry(icon: icon, title: title, value: text.deleted, isInfo: true);
    return AppPage(
      title: text.deleteAccount,
      subtitle: text.stepOf(1, 2),
      buttons: [
        FilledWideButton(
          label: text.continueLabel,
          danger: true,
          onTap: () => context.push('/settings/del2'),
        ),
        OutlineWideButton(
          label: text.keepMyAccount,
          outlined: false,
          onTap: () => context.go('/settings'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          _Big(text.thisCannotBeUndone),
          RowGroup([
            gone(AppIcon.person, text.yourAccountAndProfile),
            gone(AppIcon.calendar, text.yourRoutinesAndHistory),
            gone(AppIcon.heart, text.updatesAndRepliesYouSent),
            RowEntry(
              icon: AppIcon.people,
              title: text.peopleYouHelp,
              detail: text.theyKeepTheirOwnHistory,
              value: text.kept,
              isInfo: true,
            ),
          ]),
          OutlineWideButton(
            label: text.exportMyDataFirst,
            onTap: () => unawaited(exportTable(context, ref)),
          ),
          Text(
            text.wantABreakInsteadYouCanPause,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
        ],
      ),
    );
  }
}

/// Typing the word, and the password once more (`del2`).
class ConfirmDeleteScreen extends ConsumerStatefulWidget {
  const ConfirmDeleteScreen({super.key});

  /// The same in every language, because the label names it.
  static const word = 'DELETE';

  @override
  ConsumerState<ConfirmDeleteScreen> createState() =>
      _ConfirmDeleteScreenState();
}

class _ConfirmDeleteScreenState extends ConsumerState<ConfirmDeleteScreen> {
  final _word = TextEditingController();
  final _password = TextEditingController();
  bool _isBusy = false;
  String? _problem;

  @override
  void dispose() {
    _word.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete({required bool withPassword}) async {
    final text = AppText.of(context);
    final router = GoRouter.of(context);
    final backup = ref.read(backupProvider);
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      final isGone = await ref
          .read(accountWorkProvider)
          .delete(password: withPassword ? _password.text : null);
      if (isGone) {
        await backup.clear();
        router.go('/start/deleted');
        return;
      }
    } on SignInException catch (error) {
      _problem = signInProblemText(text, error.problem);
    }
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final withPassword =
        ref.watch(accountProvider).value?.way == SignInWay.email;
    final isReady =
        !_isBusy &&
        _word.text.trim().toUpperCase() == ConfirmDeleteScreen.word &&
        (!withPassword || _password.text.isNotEmpty);
    return PopScope(
      canPop: !_isBusy,
      child: AppPage(
        title: text.confirmItIsYou,
        subtitle: text.stepOf(2, 2),
        buttons: [
          FilledWideButton(
            label: text.deleteMyAccount,
            danger: true,
            onTap: isReady
                ? () => unawaited(_delete(withPassword: withPassword))
                : null,
          ),
          OutlineWideButton(
            label: text.cancel,
            outlined: false,
            onTap: _isBusy ? null : () => context.go('/settings'),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            AppField(
              label: text.typeDelete,
              hint: ConfirmDeleteScreen.word,
              controller: _word,
              maxLength: 20,
              enabled: !_isBusy,
              onChanged: (_) => setState(() {}),
            ),
            if (withPassword)
              AppField(
                label: text.password,
                controller: _password,
                maxLength: 200,
                secret: true,
                hints: const [AutofillHints.password],
                enabled: !_isBusy,
                onChanged: (_) => setState(() => _problem = null),
              ),
            if (_problem case final problem?)
              Semantics(
                liveRegion: true,
                child: NoteBox(icon: AppIcon.info, text: problem),
              )
            else
              Text(
                _isBusy ? text.deletingAccount : text.youMayBeAskedToSignIn,
                style: context.sizes.body.copyWith(
                  color: context.palette.quiet,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The end of the account (`del3`).
class AccountDeletedScreen extends StatelessWidget {
  const AccountDeletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.screenEdge,
                  30,
                  Sizes.screenEdge,
                  Sizes.screenEdge,
                ),
                children: [
                  _Big(text.yourAccountIsDeleted),
                  const SizedBox(height: Sizes.gap),
                  Text(
                    text.syncedDataIsRemovedFromOurServers,
                    style: context.sizes.body.copyWith(
                      color: context.palette.quiet,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.screenEdge,
                10,
                Sizes.screenEdge,
                18,
              ),
              child: FilledWideButton(
                label: text.startAgain,
                onTap: () => context.go('/start/welcome'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
