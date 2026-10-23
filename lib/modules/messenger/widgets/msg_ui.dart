import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

/// Colors of the «Хабар» mock UI derived from the app tokens, so every text
/// keeps >= 4.5:1 in both themes (also the "dim" call screen).
class MsgColors {
  MsgColors.of(BuildContext context) : _t = context.tokens;

  final AppTokens _t;

  bool get hc => _t.isHighContrast;
  Color get bg => _t.surface;
  Color get card => _t.card;
  Color get border => hc ? _t.cardBorder : _t.cardBorder;
  Color get text => _t.onSurface;
  Color get text2 => _t.onSurface2;
  Color get accent => _t.primary;
  Color get onAccent => _t.onPrimary;
  Color get outBubble => _t.primaryContainer;
  Color get onOutBubble => _t.onPrimaryContainer;
  Color get outBubbleBorder => _t.primaryContainerBorder;
  Color get green => hc ? const Color(0xFF5BE38A) : const Color(0xFF145A2E);
  Color get onGreen => hc ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  Color get red => hc ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);
  Color get onRed => hc ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  Color get callBg => hc ? const Color(0xFF000000) : const Color(0xFF232830);
  Color get onCall => const Color(0xFFFFFFFF);
  Color get callButton =>
      hc ? const Color(0xFF000000) : const Color(0xFF3A4150);
  Color get callButtonBorder =>
      hc ? const Color(0xFFFFFFFF) : const Color(0xFF3A4150);
}

/// Scrollable scene body: content is centred and fills the scene; it only
/// scrolls if the text scale makes it taller than the scene.
class SceneBody extends StatelessWidget {
  const SceneBody({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSizes.s8,
      vertical: AppSizes.s4,
    ),
  });

  final Widget child;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return ColoredBox(
      color: color ?? c.bg,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: box.maxHeight - padding.vertical,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [child],
            ),
          ),
        ),
      ),
    );
  }
}

/// A big tappable row (icon + wrapping label). Always has a text label, so
/// it is announced correctly. Min height 56 (64 for [main]).
class MsgButton extends StatelessWidget {
  const MsgButton({
    super.key,
    required this.id,
    required this.label,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.icon,
    this.borderColor,
    this.main = false,
    this.minHeight,
    this.onSwipeUp,
    this.alignStart = false,
    this.sublabel,
    this.sublabelColor,
  });

  final String id;
  final String label;
  final String? sublabel;
  final Color? sublabelColor;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final Color? borderColor;
  final bool main;
  final bool alignStart;

  /// Overrides the default min height (56, or 64 for [main]); never < 48.
  final double? minHeight;

  /// Optional «swipe up» alternative (reported once, on drag end).
  final VoidCallback? onSwipeUp;

  @override
  Widget build(BuildContext context) {
    double dy = 0;
    final content = Row(
      mainAxisAlignment: alignStart
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: foreground, size: AppSizes.iconInButton),
          const SizedBox(width: AppSizes.s8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: alignStart
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                textAlign: alignStart ? TextAlign.start : TextAlign.center,
                style: AppTypography.badge.copyWith(color: foreground),
              ),
              if (sublabel != null)
                Text(
                  sublabel!,
                  style: AppTypography.small.copyWith(
                    color: sublabelColor ?? foreground,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    Widget w = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        side: BorderSide(
          color: borderColor ?? background,
          width: AppSizes.outline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                minHeight ?? (main ? AppSizes.tapPrimary : AppSizes.tapMain),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s8,
              vertical: AppSizes.s4,
            ),
            child: content,
          ),
        ),
      ),
    );
    if (onSwipeUp != null) {
      w = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: (_) => dy = 0,
        onVerticalDragUpdate: (d) => dy += d.delta.dy,
        onVerticalDragEnd: (d) {
          if (dy <= -40 || (d.primaryVelocity ?? 0) < -500) onSwipeUp!();
        },
        child: w,
      );
    }
    return SimTarget(
      id: id,
      child: Semantics(button: true, child: w),
    );
  }
}

/// A round icon button (min 56) with a semantics label.
class MsgIconButton extends StatelessWidget {
  const MsgIconButton({
    super.key,
    required this.id,
    required this.icon,
    required this.semanticsLabel,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final String id;
  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return SimTarget(
      id: id,
      shape: TargetShape.circle,
      child: Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: background,
          shape: CircleBorder(
            side: BorderSide(
              color: borderColor ?? background,
              width: AppSizes.outline,
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: AppSizes.tapMain,
              height: AppSizes.tapMain,
              child: Icon(icon, color: foreground, size: AppSizes.icon),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chat header: the partner name on one wrapping line.
class ChatHeader extends StatelessWidget {
  const ChatHeader(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Text(name, style: AppTypography.badge.copyWith(color: c.text)),
    );
  }
}

/// A message bubble; [mine] = outgoing.
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.child, this.mine = false});

  final Widget child;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s12,
          vertical: AppSizes.s8,
        ),
        decoration: BoxDecoration(
          color: mine ? c.outBubble : c.card,
          border: Border.all(color: mine ? c.outBubbleBorder : c.border),
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        ),
        child: child,
      ),
    );
  }
}

/// Plain bubble text.
class BubbleText extends StatelessWidget {
  const BubbleText(this.text, {super.key, this.mine = false});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return Text(
      text,
      style: AppTypography.small.copyWith(color: mine ? c.onOutBubble : c.text),
    );
  }
}

/// Looks like a text field; tappable when [id] is given.
class FakeInput extends StatelessWidget {
  const FakeInput({
    super.key,
    required this.text,
    this.placeholder = false,
    this.onTap,
    this.id,
  });

  final String text;
  final bool placeholder;
  final VoidCallback? onTap;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    Widget box = Container(
      constraints: const BoxConstraints(minHeight: AppSizes.tapMain),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.border, width: AppSizes.outline),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Text(
        text,
        style: AppTypography.small.copyWith(
          color: placeholder ? c.text2 : c.text,
          fontWeight: placeholder ? FontWeight.w400 : FontWeight.w700,
        ),
      ),
    );
    if (onTap != null) {
      box = InkWell(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        onTap: onTap,
        child: box,
      );
    }
    if (id != null) {
      box = SimTarget(
        id: id!,
        child: Semantics(button: onTap != null, child: box),
      );
    }
    return box;
  }
}

/// A decorative picture of a keyboard (no keys to press, hidden from a11y).
class FakeKeyboard extends StatelessWidget {
  const FakeKeyboard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    return ExcludeSemantics(
      child: Container(
        height: 28,
        padding: const EdgeInsets.all(AppSizes.s4),
        decoration: BoxDecoration(
          color: c.card,
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(AppSizes.s8),
        ),
        child: Row(
          children: [
            for (var i = 0; i < 9; i++)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
