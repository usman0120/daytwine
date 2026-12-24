import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/backup.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the password of a backup file. [onPassword] answers with what went
/// wrong, or null when all is well. True when it went well.
Future<bool> showPasswordSheet(
  BuildContext context, {
  required String title,
  required String hint,
  required String explanation,
  required String button,
  required bool isNew,
  required Future<String?> Function(String password) onPassword,
}) async =>
    await showAppSheet<bool>(
      context,
      title: title,
      builder: (context) => _PasswordForm(
        hint: hint,
        explanation: explanation,
        button: button,
        isNew: isNew,
        onPassword: onPassword,
      ),
    ) ??
    false;

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({
    required this.hint,
    required this.explanation,
    required this.button,
    required this.isNew,
    required this.onPassword,
  });

  final String hint;
  final String explanation;
  final String button;
  final bool isNew;
  final Future<String?> Function(String password) onPassword;

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _password = TextEditingController();
  bool _shown = false;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final problem = await widget.onPassword(_password.text);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final length = _password.text.length;
    final isReady = widget.isNew ? length >= Backup.minPassword : length > 0;
    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.password,
            controller: _password,
            hint: widget.hint,
            maxLength: 200,
            secret: !_shown,
            enabled: !_busy,
            onChanged: (_) => setState(() => _problem = null),
          ),
          RowGroup([
            RowEntry.toggle(
              title: text.showThePassword,
              isOn: _shown,
              onTap: () => setState(() => _shown = !_shown),
            ),
          ]),
          if (_problem case final problem?)
            Semantics(
              liveRegion: true,
              child: NoteBox(icon: AppIcon.info, text: problem),
            )
          else
            Text(
              _busy ? text.backupTakesAMoment : widget.explanation,
              style: context.sizes.body.copyWith(color: context.palette.quiet),
            ),
          FilledWideButton(
            label: widget.button,
            onTap: isReady && !_busy ? () => unawaited(_go()) : null,
          ),
        ],
      ),
    );
  }
}
