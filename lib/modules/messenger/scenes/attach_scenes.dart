import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// Attach menu: `pick_gallery` (expected), decoys `pick_doc`, `pick_contact`.
class AttachMenuScene extends SceneSpec {
  const AttachMenuScene();

  static const _gallery = LocalizedText(
    kk: 'Галереядан сурет',
    ru: 'Фото из галереи',
  );
  static const _doc = LocalizedText(kk: 'Құжат', ru: 'Документ');
  static const _contact = LocalizedText(kk: 'Байланыс', ru: 'Контакт');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    Widget row(String id, LocalizedText label) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s4),
      child: MsgButton(
        id: id,
        label: ctx.t(label),
        alignStart: true,
        background: c.card,
        foreground: c.text,
        borderColor: c.border,
        onTap: () => ctx.report(UserAction(id, GestureKind.tap)),
      ),
    );
    return SceneBody(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('pick_gallery', _gallery),
          row('pick_doc', _doc),
          row('pick_contact', _contact),
        ],
      ),
    );
  }
}

/// Simulated gallery: four pictures, `photo_flowers` is the expected one.
class GalleryScene extends SceneSpec {
  const GalleryScene();

  static const _items = <(String, IconData, LocalizedText)>[
    ('photo_garden', Icons.park, LocalizedText(kk: 'Бақ', ru: 'Сад')),
    (
      'photo_flowers',
      Icons.local_florist,
      LocalizedText(kk: 'Гүлдер', ru: 'Цветы'),
    ),
    ('photo_tea', Icons.coffee, LocalizedText(kk: 'Шай', ru: 'Чай')),
    ('photo_yard', Icons.home, LocalizedText(kk: 'Аула', ru: 'Двор')),
  ];

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    Widget tile(int i) {
      final (id, icon, label) = _items[i];
      return Expanded(
        child: SimTarget(
          id: id,
          child: Semantics(
            button: true,
            child: Material(
              color: c.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                side: BorderSide(color: c.border, width: AppSizes.outline),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                onTap: () => ctx.report(UserAction(id, GestureKind.tap)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 72),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: c.accent, size: AppSizes.icon),
                      Text(
                        ctx.t(label),
                        textAlign: TextAlign.center,
                        style: AppTypography.small.copyWith(color: c.text),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SceneBody(
      padding: const EdgeInsets.all(AppSizes.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tile(0),
                const SizedBox(width: AppSizes.s8),
                tile(1),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tile(2),
                const SizedBox(width: AppSizes.s8),
                tile(3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The chosen photo with the big «Отправить» (`send_photo`).
class PhotoPreviewScene extends SceneSpec {
  const PhotoPreviewScene();

  static const _flowers = LocalizedText(kk: 'Гүлдер', ru: 'Цветы');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    return SceneBody(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.s8),
            decoration: BoxDecoration(
              color: c.card,
              border: Border.all(color: c.border, width: AppSizes.outline),
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_florist, color: c.accent, size: 48),
                const SizedBox(width: AppSizes.s12),
                Flexible(
                  child: Text(
                    ctx.t(_flowers),
                    style: AppTypography.badge.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          MsgButton(
            id: 'send_photo',
            main: true,
            icon: Icons.send,
            label: ctx.t(kLabelSend),
            background: c.accent,
            foreground: c.onAccent,
            onTap: () =>
                ctx.report(const UserAction('send_photo', GestureKind.tap)),
          ),
        ],
      ),
    );
  }
}
