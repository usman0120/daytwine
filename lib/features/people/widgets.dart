import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A small sky with one or two hills. It fills the space it is given.
class SmallSkyPainter extends CustomPainter {
  const SmallSkyPainter(
    this.sky, {
    required this.flip,
    this.hasSun = true,
    this.radius = 18,
    this.hasTwoHills = true,
  });

  final Sky sky;

  /// In a language that is read from the right.
  final bool flip;
  final bool hasSun;
  final double radius;
  final bool hasTwoHills;

  static final Path _far = Path()
    ..moveTo(0, 122)
    ..quadraticBezierTo(70, 92, 130, 114)
    ..quadraticBezierTo(190, 136, 240, 108)
    ..lineTo(240, 150)
    ..lineTo(0, 150)
    ..close();
  static final Path _near = Path()
    ..moveTo(0, 138)
    ..quadraticBezierTo(80, 114, 150, 132)
    ..quadraticBezierTo(220, 150, 240, 126)
    ..lineTo(240, 150)
    ..lineTo(0, 150)
    ..close();
  static final Path _low = Path()
    ..moveTo(0, 72)
    ..quadraticBezierTo(60, 48, 130, 64)
    ..quadraticBezierTo(200, 80, 260, 58)
    ..quadraticBezierTo(320, 36, 350, 68)
    ..lineTo(350, 84)
    ..lineTo(0, 84)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final colours = SkyColours.values.byName(sky.phase.name);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = colours.air);
    if (flip) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (hasSun) {
      // It stays in the half where no words are.
      final along = 0.62 + sky.along * 0.3;
      final up = 4 * sky.along * (1 - sky.along);
      canvas.drawCircle(
        Offset(size.width * along, size.height * (0.78 - 0.32 * up)),
        radius,
        Paint()..color = colours.sun,
      );
    }
    void hill(Path path, double width, double height, Color colour) {
      canvas
        ..save()
        ..translate(0, size.height - height)
        ..scale(size.width / width, 1)
        ..drawPath(path, Paint()..color = colour)
        ..restore();
    }

    if (hasTwoHills) {
      hill(_far, 240, 150, colours.far);
      hill(_near, 240, 150, colours.near);
    } else {
      hill(_low, 350, 84, colours.near);
    }
  }

  @override
  bool shouldRepaint(SmallSkyPainter old) =>
      old.sky.phase != sky.phase || old.sky.along != sky.along;
}

typedef PersonUnderSky = ({Sky sky, String name, String detail, int part});

/// Two people side by side, each under their own sky (J5).
class TwoSkies extends StatelessWidget {
  const TwoSkies(this.people, {super.key});

  final List<PersonUnderSky> people;

  @override
  Widget build(BuildContext context) {
    final flip = Directionality.of(context) == TextDirection.rtl;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 150),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final person in people)
              Expanded(
                flex: person.part,
                child: CustomPaint(
                  painter: SmallSkyPainter(person.sky, flip: flip),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      20,
                      20,
                      8,
                      58,
                    ),
                    child: _UnderSky(person, size: person.part > 2 ? 22 : 18),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnderSky extends StatelessWidget {
  const _UnderSky(this.person, {required this.size});

  final PersonUnderSky person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ink = SkyColours.values.byName(person.sky.phase.name).ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          person.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.sizes.sheetTitle.copyWith(fontSize: size, color: ink),
        ),
        Text(person.detail, style: context.sizes.detail.copyWith(color: ink)),
      ],
    );
  }
}

/// What went wrong while sharing, in the person's words.
String shareProblemText(AppText text, ShareProblem problem) =>
    switch (problem) {
      ShareProblem.offline => text.shareOffline,
      ShareProblem.signedOut => text.shareNeedsSignIn,
      ShareProblem.syncOff => text.shareNeedsSync,
      ShareProblem.unknown => text.shareUnknownCode,
      ShareProblem.used => text.shareUsedCode,
      ShareProblem.own => text.shareOwnCode,
      ShareProblem.tooMany => text.shareTooMany(PeopleStore.maxPlans),
      ShareProblem.refused => text.shareRefused,
    };

/// Runs something that needs the other side, and tells what went wrong. Null
/// when it did not work.
Future<T?> tryShare<T>(BuildContext context, Future<T> Function() work) async {
  final text = AppText.of(context);
  try {
    return await work();
  } on ShareException catch (error) {
    if (!context.mounted) return null;
    showNotice(
      context,
      shareProblemText(text, error.problem),
      action: switch (error.problem) {
        ShareProblem.syncOff => (
          label: text.open,
          onTap: () => unawaited(context.push('/settings/datas')),
        ),
        ShareProblem.signedOut => (
          label: text.signIn,
          onTap: () => unawaited(context.push('/start/signin?again=1')),
        ),
        _ => null,
      },
    );
    return null;
  }
}

/// Sharing needs an account and a name that others see. It asks for what is
/// missing, and is false when the person went back.
Future<bool> readyToShare(BuildContext context, WidgetRef ref) async {
  final accounts = AccountStore(ref.read(databaseProvider));
  var account = await accounts.read();
  if (account == null) {
    if (!context.mounted) return false;
    await context.push('/start/signin?next=back');
    account = await accounts.read();
    if (account == null) return false;
  }
  if (account.name.trim().isNotEmpty) return true;
  if (!context.mounted) return false;
  final name = await showAppSheet<String>(
    context,
    title: AppText.of(context).whatShouldPeopleCallYou,
    builder: (context) => const _NameForm(),
  );
  if (name == null) return false;
  await ref.read(accountWorkProvider).rename(name);
  return true;
}

class _NameForm extends StatefulWidget {
  const _NameForm();

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        AppField(
          label: text.name,
          controller: _name,
          maxLength: PeopleStore.maxName,
          onChanged: (_) => setState(() {}),
        ),
        Text(
          text.thisIsTheNamePeopleYouShare,
          style: context.sizes.body.copyWith(color: context.palette.quiet),
        ),
        FilledWideButton(
          label: text.save,
          onTap: _name.text.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(_name.text.trim()),
        ),
      ],
    );
  }
}

/// Asks once more before something ends (`leave`, S7). [isEnd] says that
/// another person loses access.
Future<bool> askToEnd(
  BuildContext context, {
  required String yes,
  bool isEnd = true,
}) async =>
    await showAppSheet<bool>(
      context,
      title: AppText.of(context).areYouSure,
      builder: (context) {
        final text = AppText.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            if (isEnd)
              Text(
                text.accessEndsWhenBothPhonesAreOnline,
                style: context.sizes.body.copyWith(
                  color: context.palette.quiet,
                ),
              ),
            FilledWideButton(
              label: yes,
              danger: true,
              onTap: () => Navigator.of(context).pop(true),
            ),
            OutlineWideButton(
              label: text.cancel,
              outlined: false,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    ) ??
    false;

/// A line of quiet words.
class Quiet extends StatelessWidget {
  const Quiet(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Text(
    words,
    style: context.sizes.body.copyWith(color: context.palette.quiet),
  );
}

/// One large sentence.
class BigSentence extends StatelessWidget {
  const BigSentence(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Text(
    words,
    style: context.sizes.bigSentence.copyWith(color: context.palette.text),
  );
}

/// A dot in the colour of a routine.
Color fillOf(String colour) =>
    (RoutineColour.values.asNameMap()[colour] ?? RoutineColour.indigo).fill;
