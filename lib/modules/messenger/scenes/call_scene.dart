import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

enum CallStage { active, incoming }

/// The dark call screen.
/// - `active`: «Динамик» (`speaker`, toggles, state kept in `data('speaker')`)
///   and the red «Завершить» (`end_call`).
/// - `incoming`: the green «Принять» (`accept`; tap OR swipe up) and the red
///   «Сбросить» (`decline`).
class CallScene extends SceneSpec {
  const CallScene(this.stage, {this.name = kNameAigerim});

  final CallStage stage;
  final LocalizedText name;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _CallView(stage: stage, name: name, ctx: ctx);
}

class _CallView extends StatefulWidget {
  const _CallView({required this.stage, required this.name, required this.ctx});

  final CallStage stage;
  final LocalizedText name;
  final SceneContext ctx;

  @override
  State<_CallView> createState() => _CallViewState();
}

class _CallViewState extends State<_CallView> {
  static const _statusActive = LocalizedText(
    kk: 'Сөйлесіп жатыр',
    ru: 'Идёт разговор',
  );
  static const _statusIncoming = LocalizedText(
    kk: 'Қоңырау келді',
    ru: 'Звонит вам',
  );
  static const _accept = LocalizedText(kk: 'Қабылдау', ru: 'Принять');
  static const _decline = LocalizedText(kk: 'Тастау', ru: 'Сбросить');
  static const _speakerOn = LocalizedText(
    kk: 'Динамик қосулы',
    ru: 'Динамик включён',
  );

  bool get _speaker => widget.ctx.data('speaker') == '1';

  void _toggleSpeaker() {
    setState(() => widget.ctx.setData('speaker', _speaker ? '0' : '1'));
    widget.ctx.report(const UserAction('speaker', GestureKind.tap));
  }

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    final ctx = widget.ctx;
    final incoming = widget.stage == CallStage.incoming;
    return SceneBody(
      color: c.callBg,
      padding: const EdgeInsets.all(AppSizes.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ctx.t(widget.name),
            textAlign: TextAlign.center,
            style: AppTypography.badge.copyWith(color: c.onCall, height: 1.2),
          ),
          Text(
            ctx.t(incoming ? _statusIncoming : _statusActive),
            textAlign: TextAlign.center,
            style: AppTypography.small.copyWith(color: c.onCall, height: 1.2),
          ),
          const SizedBox(height: AppSizes.s4),
          if (incoming) ...[
            MsgButton(
              id: 'accept',
              icon: Icons.call,
              label: ctx.t(_accept),
              background: c.green,
              foreground: c.onGreen,
              borderColor: c.hc ? c.onCall : null,
              onTap: () =>
                  ctx.report(const UserAction('accept', GestureKind.tap)),
              onSwipeUp: () =>
                  ctx.report(const UserAction('accept', GestureKind.swipeUp)),
            ),
            const SizedBox(height: AppSizes.s4),
            MsgButton(
              id: 'decline',
              icon: Icons.call_end,
              label: ctx.t(_decline),
              background: c.red,
              foreground: c.onRed,
              onTap: () =>
                  ctx.report(const UserAction('decline', GestureKind.tap)),
            ),
          ] else ...[
            MsgButton(
              id: 'speaker',
              icon: _speaker ? Icons.volume_up : Icons.volume_down,
              label: ctx.t(_speaker ? _speakerOn : kLabelSpeaker),
              background: c.callButton,
              foreground: c.onCall,
              borderColor: c.callButtonBorder,
              onTap: _toggleSpeaker,
            ),
            const SizedBox(height: AppSizes.s4),
            MsgButton(
              id: 'end_call',
              icon: Icons.call_end,
              label: ctx.t(kLabelEndCall),
              background: c.red,
              foreground: c.onRed,
              onTap: () =>
                  ctx.report(const UserAction('end_call', GestureKind.tap)),
            ),
          ],
        ],
      ),
    );
  }
}
