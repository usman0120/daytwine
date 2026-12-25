import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What to tell the person when signing in did not work.
String signInProblemText(AppText text, SignInProblem problem) =>
    switch (problem) {
      SignInProblem.offline => text.signInNoConnection,
      SignInProblem.wrongPassword => text.signInWrong,
      SignInProblem.weakPassword => text.signInWeak,
      SignInProblem.badEmail => text.signInBadEmail,
      SignInProblem.tooMany => text.signInTooMany,
      SignInProblem.otherOwner => text.signInOtherOwner,
      SignInProblem.notAvailable || SignInProblem.other => text.signInOther,
    };

/// Creates an account or opens one (`signin`, X3).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({this.restores = false, this.next, super.key});

  static const minPassword = 10;
  static const age = 16;

  /// The person had an account before and wants their routines back.
  final bool restores;

  /// Where to go afterwards, when something else needed the account.
  /// `back` returns to the page that asked for it.
  final String? next;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isOld = false;
  String? _busy;
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go(Future<bool> Function() signIn) async {
    final text = AppText.of(context);
    setState(() {
      _busy = widget.restores ? text.gettingYourRoutines : text.signIn;
      _problem = null;
    });
    try {
      if (!await signIn()) {
        if (mounted) setState(() => _busy = null);
        return;
      }
    } on SignInException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _problem = signInProblemText(text, error.problem);
      });
      return;
    }
    if (!mounted) return;
    final router = GoRouter.of(context);
    if (widget.next == 'back') return router.pop(true);
    if (!widget.restores) {
      return router
          .pushReplacement<void>(widget.next ?? '/settings/profile')
          .ignore();
    }
    final sync = ref.read(syncProvider);
    final settings = ref.read(settingsStoreProvider);
    final outcome = await sync.run(force: true);
    await settings.change((s) => s.copyWith(started: true));
    if (!mounted) return;
    showNotice(
      context,
      outcome == SyncOutcome.done
          ? text.yourRoutinesAreBack
          : text.noConnectionTryLater,
    );
    router.go('/today');
  }

  Future<void> _forgot() async {
    final text = AppText.of(context);
    if (!_email.text.contains('@')) {
      setState(() => _problem = text.writeYourEmailFirst);
      return;
    }
    setState(() => _problem = null);
    try {
      await ref.read(accountWorkProvider).sendPasswordMail(_email.text);
      if (mounted) showNotice(context, text.weSentAResetLinkToYour);
    } on SignInException catch (error) {
      if (!mounted) return;
      setState(() => _problem = signInProblemText(text, error.problem));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final work = ref.watch(accountWorkProvider);
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    final isFree = _busy == null;
    // Someone who has an account said so when they made it.
    final isOld = _isOld || widget.restores;
    final isReady =
        isFree &&
        isOld &&
        _email.text.contains('@') &&
        _password.text.length >= SignInScreen.minPassword;
    return PopScope(
      canPop: isFree,
      child: AppPage(
        title: text.signIn,
        subtitle: text.neededOnlyForBackupAndSharing,
        buttons: [
          FilledWideButton(
            label:
                _busy ?? (widget.restores ? text.signIn : text.createAccount),
            onTap: isReady
                ? () => unawaited(
                    _go(() async {
                      await work.withEmail(_email.text, _password.text);
                      return true;
                    }),
                  )
                : null,
          ),
          OutlineWideButton(
            label: text.iForgotMyPassword,
            outlined: false,
            onTap: isFree ? () => unawaited(_forgot()) : null,
          ),
        ],
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Sizes.gap,
            children: [
              if (work.hasGoogle) ...[
                FilledWideButton(
                  label: text.continueWithGoogle,
                  onTap: !isFree
                      ? null
                      : isOld
                      ? () => unawaited(_go(work.withGoogle))
                      : () => setState(
                          () =>
                              _problem = text.sayYourAgeFirst(SignInScreen.age),
                        ),
                ),
                Text(text.orUseYourEmail, style: quiet),
              ],
              AppField(
                label: text.email,
                hint: text.emailExample,
                controller: _email,
                maxLength: 254,
                isEmail: true,
                hints: const [AutofillHints.email],
                enabled: isFree,
                onChanged: (_) => setState(() => _problem = null),
              ),
              AppField(
                label: text.password,
                hint: text.atLeast10Characters,
                controller: _password,
                maxLength: 200,
                secret: true,
                hints: [
                  if (widget.restores)
                    AutofillHints.password
                  else
                    AutofillHints.newPassword,
                ],
                enabled: isFree,
                onChanged: (_) => setState(() => _problem = null),
              ),
              if (_problem case final problem?)
                Semantics(
                  liveRegion: true,
                  child: NoteBox(icon: AppIcon.info, text: problem),
                ),
              if (!widget.restores)
                RowGroup([
                  RowEntry.check(
                    title: text.iAm16OrOlder(SignInScreen.age),
                    detail: text.youngerChildrenUseAProfileOnA,
                    isOn: _isOld,
                    onTap: isFree
                        ? () => setState(() {
                            _isOld = !_isOld;
                            _problem = null;
                          })
                        : null,
                  ),
                ]),
              Text(text.byContinuingYouAgreeToTheTerms, style: quiet),
              RowGroup([
                RowEntry(
                  icon: AppIcon.document,
                  title: text.termsOfUse,
                  onTap: () => context.push('/settings/terms'),
                ),
                RowEntry(
                  icon: AppIcon.document,
                  title: text.privacyPolicy,
                  onTap: () => context.push('/settings/legalp'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
