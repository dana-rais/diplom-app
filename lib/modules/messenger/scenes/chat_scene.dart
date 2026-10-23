import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// What the chat screen shows.
/// - `empty`: empty input (`input`), send (`send`) looks inactive.
/// - `keyboard`: simulated keyboard + the suggestion chips (`suggestions`,
///   one SimTarget, `enterText` with value `how_are_you` / `hello`).
/// - `typed`: input holds «Как дела?», the send button is active.
/// - `sent`: the outgoing bubble with read ticks (`ticks`).
/// - `attach`: chat with the paperclip (`attach`) next to the input.
enum ChatStage { empty, keyboard, typed, sent, attach }

class ChatScene extends SceneSpec {
  const ChatScene(this.stage, {this.partner = kNameArman, this.incoming});

  final ChatStage stage;
  final LocalizedText partner;

  /// The last received message.
  final LocalizedText? incoming;

  static const _armanSaid = LocalizedText(
    kk: 'Сәлем, әже!',
    ru: 'Привет, бабушка!',
  );
  static const _delivered = LocalizedText(kk: 'Жеткізілді', ru: 'Доставлено');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final c = MsgColors.of(context);
    final typed = stage == ChatStage.typed;
    final said = incoming ?? _armanSaid;
    final inputRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (stage == ChatStage.attach) ...[
          MsgIconButton(
            id: 'attach',
            icon: Icons.attach_file,
            semanticsLabel: ctx.t(kLabelAttach),
            background: c.card,
            foreground: c.text,
            borderColor: c.border,
            onTap: () =>
                ctx.report(const UserAction('attach', GestureKind.tap)),
          ),
          const SizedBox(width: AppSizes.s8),
        ],
        Expanded(
          child: FakeInput(
            id: stage == ChatStage.empty ? 'input' : null,
            text: typed ? ctx.t(kTextHowAreYou) : ctx.t(kInputHint),
            placeholder: !typed,
            onTap: stage == ChatStage.empty
                ? () => ctx.report(const UserAction('input', GestureKind.tap))
                : null,
          ),
        ),
        const SizedBox(width: AppSizes.s8),
        MsgIconButton(
          id: 'send',
          icon: Icons.send,
          semanticsLabel: ctx.t(kLabelSend),
          background: typed ? c.accent : c.card,
          foreground: typed ? c.onAccent : c.text,
          borderColor: typed ? c.accent : c.border,
          onTap: () => ctx.report(const UserAction('send', GestureKind.tap)),
        ),
      ],
    );

    final children = <Widget>[
      if (stage != ChatStage.keyboard) ChatHeader(ctx.t(partner)),
    ];
    const gap = SizedBox(height: AppSizes.s8);
    switch (stage) {
      case ChatStage.empty:
      case ChatStage.attach:
        children
          ..add(gap)
          ..add(Bubble(child: BubbleText(ctx.t(said))))
          ..add(gap)
          ..add(inputRow);
      case ChatStage.keyboard:
        children
          ..add(
            SimTarget(
              id: 'suggestions',
              child: Wrap(
                spacing: AppSizes.s8,
                runSpacing: AppSizes.s8,
                children: [
                  _Chip(
                    label: ctx.t(kTextHowAreYou),
                    onTap: () {
                      ctx.setData('typed', '1');
                      ctx.report(
                        const UserAction(
                          'suggestions',
                          GestureKind.enterText,
                          value: 'how_are_you',
                        ),
                      );
                    },
                  ),
                  _Chip(
                    label: ctx.t(kTextHello),
                    onTap: () => ctx.report(
                      const UserAction(
                        'suggestions',
                        GestureKind.enterText,
                        value: 'hello',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          ..add(gap)
          ..add(const FakeKeyboard());
      case ChatStage.typed:
        children
          ..add(gap)
          ..add(inputRow)
          ..add(gap)
          ..add(const FakeKeyboard());
      case ChatStage.sent:
        children
          ..add(gap)
          ..add(
            Bubble(
              mine: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  BubbleText(ctx.t(kTextHowAreYou), mine: true),
                  const SizedBox(height: AppSizes.s4),
                  _Ticks(
                    label: ctx.t(_delivered),
                    onTap: () =>
                        ctx.report(const UserAction('ticks', GestureKind.tap)),
                  ),
                ],
              ),
            ),
          );
    }
    return SceneBody(
      padding: const EdgeInsets.all(AppSizes.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return Material(
      color: c.card,
      shape: StadiumBorder(
        side: BorderSide(color: c.accent, width: AppSizes.outline),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.tapMain,
            minWidth: AppSizes.tapMain,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: AppTypography.badge.copyWith(color: c.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ticks extends StatelessWidget {
  const _Ticks({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return SimTarget(
      id: 'ticks',
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.s8),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapMin),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.done_all, color: c.onOutBubble, size: AppSizes.icon),
                const SizedBox(width: AppSizes.s4),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.small.copyWith(color: c.onOutBubble),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
