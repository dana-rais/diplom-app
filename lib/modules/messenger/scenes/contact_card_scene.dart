import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// A contact card: name, number, the big green «Позвонить» (`call`) and a
/// decoy «Написать» (`write`).
class ContactCardScene extends SceneSpec {
  const ContactCardScene();

  static const _callLabel = LocalizedText(kk: 'Қоңырау шалу', ru: 'Позвонить');
  static const _writeLabel = LocalizedText(kk: 'Жазу', ru: 'Написать');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    return SceneBody(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s8,
        vertical: AppSizes.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ctx.t(kNameAigerim),
            textAlign: TextAlign.center,
            style: AppTypography.badge.copyWith(color: c.text, height: 1.2),
          ),
          Text(
            kNumberAigerim,
            textAlign: TextAlign.center,
            style: AppTypography.small.copyWith(color: c.text2, height: 1.2),
          ),
          const SizedBox(height: AppSizes.s4),
          MsgButton(
            id: 'call',
            main: true,
            icon: Icons.call,
            label: ctx.t(_callLabel),
            background: c.green,
            foreground: c.onGreen,
            onTap: () => ctx.report(const UserAction('call', GestureKind.tap)),
          ),
          const SizedBox(height: AppSizes.s4),
          MsgButton(
            id: 'write',
            minHeight: AppSizes.tapMin,
            icon: Icons.chat_bubble_outline,
            label: ctx.t(_writeLabel),
            background: c.card,
            foreground: c.text,
            borderColor: c.border,
            onTap: () => ctx.report(const UserAction('write', GestureKind.tap)),
          ),
        ],
      ),
    );
  }
}
