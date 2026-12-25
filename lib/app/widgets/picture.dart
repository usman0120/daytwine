import 'dart:async';
import 'dart:ui';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/platform/phone.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Shows exactly what would be shared, and shares it.
class PictureSheet extends StatefulWidget {
  const PictureSheet({
    required this.phone,
    required this.child,
    this.note,
    super.key,
  });

  final Phone phone;
  final Widget child;
  final String? note;

  @override
  State<PictureSheet> createState() => _PictureSheetState();
}

class _PictureSheetState extends State<PictureSheet> {
  final GlobalKey _picture = GlobalKey();

  Future<void> _share() async {
    final text = AppText.of(context);
    final shared = await sharePicture(widget.phone, _picture);
    if (!mounted) return;
    if (shared) {
      Navigator.of(context).pop();
    } else {
      showNotice(context, text.couldNotShare);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Sizes.gap,
    children: [
      Picture(pictureKey: _picture, child: widget.child),
      if (widget.note case final note?)
        Text(
          note,
          style: context.sizes.body.copyWith(color: context.palette.quiet),
        ),
      FilledWideButton(
        label: AppText.of(context).shareAsAPicture,
        onTap: _share,
      ),
    ],
  );
}

/// Something that can be shared as a picture, with the name of the app below.
class Picture extends StatelessWidget {
  const Picture({required this.pictureKey, required this.child, super.key});

  static const double _width = 350;

  final GlobalKey pictureKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    // It looks the same on every phone, also with large text.
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: RepaintBoundary(
        key: pictureKey,
        child: Container(
          width: _width,
          color: context.palette.background,
          padding: const EdgeInsets.all(Sizes.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: Sizes.gap,
            children: [
              child,
              Text(
                'Daytwine',
                style: context.sizes.button.copyWith(
                  color: context.palette.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Opens Android's share menu with what [key] shows. False when it failed.
Future<bool> sharePicture(Phone phone, GlobalKey key) async {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderRepaintBoundary) return false;
  final image = await box.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return false;
  return await phone.sharePicture(Uint8List.sublistView(bytes));
}
