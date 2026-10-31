import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

import '../content/cyber_case.dart';
import '../content/cyber_palette.dart';

/// Step 1 of a scenario: the scam call / SMS / message as a «phone screen».
///
/// Tapping the speech bubble plays the caller line (`progress`). On calls,
/// «Динамик» only reports `progress`; «Завершить» sets `hung_up=1` and
/// reports a tap on `hang_up` (accepted via `alsoAccept`, never a miss). The
/// panel button «Выбрать» moves on to the choice.
class CyberSituationScene extends SceneSpec {
  const CyberSituationScene(this.scenario);

  final CyberCase scenario;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _SituationView(scenario: scenario, ctx: ctx);
}

const _speaker = LocalizedText(kk: 'Динамик', ru: 'Динамик');
const _hangUp = LocalizedText(kk: 'Аяқтау', ru: 'Завершить');
const _talking = LocalizedText(kk: 'Әңгіме жүріп жатыр', ru: 'Идёт разговор');
const _says = LocalizedText(
  kk: 'Қоңырау шалушы айтады',
  ru: 'Звонящий говорит',
);
const _smsText = LocalizedText(kk: 'SMS мәтіні', ru: 'Текст SMS');
const _msgText = LocalizedText(kk: 'Хабарлама', ru: 'Сообщение');
const _listen = LocalizedText(
  kk: 'Тыңдау үшін басыңыз',
  ru: 'Нажмите, чтобы прослушать',
);

class _SituationView extends StatefulWidget {
  const _SituationView({required this.scenario, required this.ctx});

  final CyberCase scenario;
  final SceneContext ctx;

  @override
  State<_SituationView> createState() => _SituationViewState();
}

class _SituationViewState extends State<_SituationView> {
  bool _speakerOn = false;

  CyberCase get _c => widget.scenario;
  SceneContext get _ctx => widget.ctx;

  void _playLine() {
    _ctx.playVoice('${_c.lessonId}.caller');
    _ctx.report(const UserAction('caller_line', GestureKind.progress));
  }

  void _toggleSpeaker() {
    setState(() => _speakerOn = !_speakerOn);
    _ctx.report(const UserAction('speaker', GestureKind.progress));
  }

  void _endCall() {
    _ctx.setData('hung_up', '1');
    _ctx.report(const UserAction('hang_up', GestureKind.tap));
  }

  @override
  Widget build(BuildContext context) {
    final isCall = _c.kind == CyberKind.call;
    final header = switch (_c.kind) {
      CyberKind.call => _says,
      CyberKind.sms => _smsText,
      CyberKind.message => _msgText,
    };
    return ColoredBox(
      color: CyberPalette.screen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const ExcludeSemantics(
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Color(0xFF4A5362),
                          child: Icon(
                            Icons.person,
                            color: CyberPalette.onScreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _ctx.t(_c.sender),
                              style: AppTypography.label.copyWith(
                                color: CyberPalette.onScreen,
                              ),
                            ),
                            Text(
                              _ctx.t(_c.senderSub),
                              style: AppTypography.small.copyWith(
                                color: CyberPalette.onScreen2,
                              ),
                            ),
                            if (isCall)
                              Text(
                                _ctx.t(_talking),
                                style: AppTypography.small.copyWith(
                                  color: CyberPalette.onScreen2,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s12),
                  _Bubble(
                    header: _ctx.t(header),
                    hint: _ctx.t(_listen),
                    text: _ctx.t(_c.fullText),
                    onTap: _playLine,
                  ),
                ],
              ),
            ),
          ),
          if (isCall)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.s12,
                0,
                AppSizes.s12,
                AppSizes.s8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SimTarget(
                      id: 'speaker',
                      child: _RoundAction(
                        icon: _speakerOn ? Icons.volume_up : Icons.volume_down,
                        label: _ctx.t(_speaker),
                        fill: _speakerOn ? const Color(0xFF4A5362) : null,
                        border: CyberPalette.ring,
                        selected: _speakerOn,
                        onTap: _toggleSpeaker,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: SimTarget(
                      id: 'hang_up',
                      child: _RoundAction(
                        icon: Icons.call_end,
                        label: _ctx.t(_hangUp),
                        fill: CyberPalette.hangUp,
                        onTap: _endCall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.header,
    required this.hint,
    required this.text,
    required this.onTap,
  });

  final String header, hint, text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    return Semantics(
      button: true,
      label: '$header. $text',
      hint: hint,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: CyberPalette.bubble,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapMin),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.graphic_eq,
                        color: CyberPalette.onBubble2,
                        size: 24,
                      ),
                      const SizedBox(width: AppSizes.s8),
                      Expanded(
                        child: Text(
                          header,
                          style: AppTypography.small.copyWith(
                            color: CyberPalette.onBubble2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s4),
                  Text(
                    text,
                    style: AppTypography.small.copyWith(
                      color: CyberPalette.onBubble,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.fill,
    this.border,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? fill, border;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.tapMain),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSizes.tapMain,
              height: AppSizes.tapMain,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: border == null
                    ? null
                    : Border.all(color: border!, width: AppSizes.outline),
              ),
              child: Icon(icon, color: CyberPalette.onScreen),
            ),
            const SizedBox(height: AppSizes.s4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.small.copyWith(
                color: CyberPalette.onScreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
