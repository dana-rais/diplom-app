import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// Phone app: a list of contacts with large names. Every row reports a tap on
/// its own id (`contact_arman`, `contact_aigerim`, `contact_pharmacy`).
class ContactsScene extends SceneSpec {
  const ContactsScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    Widget row(String id, LocalizedText name) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s4),
      child: MsgButton(
        id: id,
        label: ctx.t(name),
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
          row('contact_arman', kNameArman),
          row('contact_aigerim', kNameAigerim),
          row('contact_pharmacy', kNamePharmacy),
        ],
      ),
    );
  }
}
