import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';

import '../widgets/double_tap_detector.dart';
import '../widgets/scene_kit.dart';

/// A photo (id `photo`) that zooms in and out on a double tap. The first tap
/// of a pair reports `progress`; the pair reports `doubleTap`. With [decoy] a
/// second photo (`photo_other`) reports a plain `tap` instead.
class DoubleTapPhotoScene extends SceneSpec {
  const DoubleTapPhotoScene({this.startZoomed = false, this.decoy = false});

  final bool startZoomed;
  final bool decoy;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _DoubleTapPhoto(spec: this, ctx: ctx);
}

class _DoubleTapPhoto extends StatefulWidget {
  const _DoubleTapPhoto({required this.spec, required this.ctx});

  final DoubleTapPhotoScene spec;
  final SceneContext ctx;

  @override
  State<_DoubleTapPhoto> createState() => _DoubleTapPhotoState();
}

class _DoubleTapPhotoState extends State<_DoubleTapPhoto> {
  late bool _zoomed = widget.spec.startZoomed;

  static const _photoLabel = LocalizedText(
    kk: 'Гүлдер фотосы',
    ru: 'Фото с цветами',
  );
  static const _otherLabel = LocalizedText(
    kk: 'Пейзаж фотосы',
    ru: 'Фото пейзажа',
  );
  static const _zoomedText = LocalizedText(kk: 'Үлкейтілген', ru: 'Увеличено');
  static const _normalText = LocalizedText(kk: 'Кәдімгі', ru: 'Обычный размер');

  void _doubleTap() {
    setState(() => _zoomed = !_zoomed);
    widget.ctx.report(const UserAction('photo', GestureKind.doubleTap));
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final compact = widget.spec.decoy;
    final w = _zoomed ? 240.0 : (compact ? 112.0 : 150.0);
    final h = _zoomed ? 130.0 : (compact ? 84.0 : 100.0);
    final photo = SimTarget(
      key: const ValueKey('photo'),
      id: 'photo',
      child: Semantics(
        button: true,
        label: ctx.t(_photoLabel),
        onTap: _doubleTap,
        excludeSemantics: true,
        child: DoubleTapDetector(
          onFirstTap: () =>
              ctx.report(const UserAction('photo', GestureKind.progress)),
          onDoubleTap: _doubleTap,
          child: PhotoTile(icon: Icons.local_florist, width: w, height: h),
        ),
      ),
    );
    Widget? other;
    if (widget.spec.decoy) {
      void onTap() =>
          ctx.report(const UserAction('photo_other', GestureKind.tap));
      other = Semantics(
        button: true,
        label: ctx.t(_otherLabel),
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('photo_other'),
          onTap: onTap,
          child: PhotoTile(icon: Icons.landscape, width: w, height: h),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (other == null)
            photo
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [photo, other],
            ),
          const SizedBox(height: 8),
          SceneCaption(ctx.t(_zoomed ? _zoomedText : _normalText)),
        ],
      ),
    );
  }
}
