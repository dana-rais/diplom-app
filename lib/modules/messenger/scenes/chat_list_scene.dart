import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// «Хабар» chat list: `chat_arman` and `chat_aigerim`.
class ChatListScene extends SceneSpec {
  const ChatListScene();

  static const _armanLast = LocalizedText(
    kk: 'Сәлем, әже!',
    ru: 'Привет, бабушка!',
  );
  static const _aigerimLast = LocalizedText(
    kk: 'Кешке қоңырау',
    ru: 'Позвони вечером',
  );

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    Widget row(String id, LocalizedText name, LocalizedText last) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s8),
      child: MsgButton(
        id: id,
        label: ctx.t(name),
        sublabel: ctx.t(last),
        sublabelColor: c.text2,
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
          row('chat_aigerim', kNameAigerim, _aigerimLast),
          row('chat_arman', kNameArman, _armanLast),
        ],
      ),
    );
  }
}
