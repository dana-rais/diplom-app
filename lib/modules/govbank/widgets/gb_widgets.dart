import 'package:flutter/material.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

/// The two fictional apps of the module. Colours come from the app tokens
/// only (no real brand palette).
enum GbBrand {
  bank(
    name: LocalizedText(kk: 'Демо Банк', ru: 'Демо Банк'),
    abbr: 'ДБ',
    icon: Icons.account_balance,
  ),
  gov(
    name: LocalizedText(kk: 'Госуслуги-Демо', ru: 'Госуслуги-Демо'),
    abbr: 'ГД',
    icon: Icons.assured_workload,
  );

  const GbBrand({required this.name, required this.abbr, required this.icon});

  final LocalizedText name;
  final String abbr;
  final IconData icon;
}

/// Scrolling page inside a scene: every scene is at most 288x260 (badge strip
/// included) at 150% text, so content scrolls instead of being cut.
class GbPage extends StatelessWidget {
  const GbPage({
    super.key,
    required this.ctx,
    required this.children,
    this.brand,
    this.title,
  });

  final SceneContext ctx;
  final GbBrand? brand;
  final LocalizedText? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (brand != null) _header(context, t),
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s8),
                child: Text(
                  ctx.t(title!),
                  style: AppTypography.label.copyWith(color: t.onSurface),
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppTokens t) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.s8),
    child: Row(
      children: [
        ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(brand!.icon, color: t.onPrimary, size: 24),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            ctx.t(brand!.name),
            style: AppTypography.small.copyWith(
              color: t.onSurface2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Large button (64 dp primary, 56 dp secondary). Reports on tap-up.
class GbButton extends StatelessWidget {
  const GbButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = true,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = filled ? t.onPrimary : t.primary;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: filled ? t.primary : t.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          side: BorderSide(color: t.primary, width: AppSizes.outline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: filled ? AppSizes.tapPrimary : AppSizes.tapMain,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s12,
                vertical: AppSizes.s8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: fg, size: AppSizes.iconInButton),
                    const SizedBox(width: AppSizes.s8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.label.copyWith(color: fg),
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

/// A list row (menu item, search result, notification, suggestion chip).
class GbTile extends StatelessWidget {
  const GbTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = subtitle == null ? title : '$title. $subtitle';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: t.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          side: BorderSide(color: t.primary, width: AppSizes.outline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapPrimary),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s12,
                vertical: AppSizes.s8,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: t.primary, size: AppSizes.icon),
                    const SizedBox(width: AppSizes.s12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.label.copyWith(
                            color: t.onSurface,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: AppTypography.small.copyWith(
                              color: t.onSurface2,
                            ),
                          ),
                      ],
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

/// Plain card with body text lines.
class GbCard extends StatelessWidget {
  const GbCard({super.key, required this.child, this.emphasis = false});

  final Widget child;

  /// Thick highlighted border (the confirmation screen).
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        border: Border.all(
          color: emphasis ? t.neutralBorder : t.cardBorder,
          width: emphasis ? 4 : AppSizes.outline,
        ),
      ),
      child: Padding(padding: const EdgeInsets.all(AppSizes.s12), child: child),
    );
  }
}

/// Gentle, non-red notice (soft mismatch, hints).
class GbNotice extends StatelessWidget {
  const GbNotice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.neutralFeedback,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          border: Border.all(color: t.neutralBorder, width: AppSizes.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s12),
          child: Text(
            text,
            style: AppTypography.small.copyWith(color: t.onSurface),
          ),
        ),
      ),
    );
  }
}

/// Numbered round marker («1», «2») used on confirmation screens.
class GbMarker extends StatelessWidget {
  const GbMarker(this.number, {super.key});

  final int number;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.primary,
          shape: BoxShape.circle,
          border: Border.all(color: t.neutralBorder, width: AppSizes.outline),
        ),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Text(
              '$number',
              style: AppTypography.small.copyWith(
                color: t.onPrimary,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Key of the 72 dp pin pad.
class GbPinKey extends StatelessWidget {
  const GbPinKey({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: t.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          side: BorderSide(color: t.primary, width: AppSizes.outline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          child: SizedBox(
            width: AppSizes.pinKey,
            height: AppSizes.pinKey,
            child: Center(
              child: icon != null
                  ? Icon(icon, color: t.primary, size: AppSizes.icon)
                  : Text(
                      label,
                      style: AppTypography.label.copyWith(color: t.onSurface),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 3x4 pin pad with 72 dp keys. The caller wraps it in ONE `SimTarget`.
class GbPinPad extends StatelessWidget {
  const GbPinPad({
    super.key,
    required this.onDigit,
    required this.onBack,
    required this.backLabel,
  });

  final void Function(String digit) onDigit;
  final VoidCallback onBack;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    Widget key(String d) => GbPinKey(label: d, onTap: () => onDigit(d));
    const gap = SizedBox(width: AppSizes.s8, height: AppSizes.s8);
    Widget row(List<Widget> cells) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < cells.length; i++) ...[if (i > 0) gap, cells[i]],
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row([key('1'), key('2'), key('3')]),
        gap,
        row([key('4'), key('5'), key('6')]),
        gap,
        row([key('7'), key('8'), key('9')]),
        gap,
        row([
          const SizedBox(width: AppSizes.pinKey, height: AppSizes.pinKey),
          key('0'),
          GbPinKey(
            label: '⌫',
            icon: Icons.backspace_outlined,
            semanticsLabel: backLabel,
            onTap: onBack,
          ),
        ]),
      ],
    );
  }
}

/// Four boxes showing how many digits were typed. [digits] are shown as
/// numbers when [reveal], otherwise as filled dots.
class GbDots extends StatelessWidget {
  const GbDots({
    super.key,
    required this.digits,
    required this.reveal,
    required this.semanticsLabel,
  });

  final String digits;
  final bool reveal;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: AppSizes.s8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(AppSizes.s12),
                border: Border.all(
                  color: i < digits.length ? t.primary : t.cardBorder,
                  width: AppSizes.outline,
                ),
              ),
              child: SizedBox(
                width: 48,
                height: 52,
                child: Center(
                  child: i >= digits.length
                      ? const SizedBox.shrink()
                      : reveal
                      ? Text(
                          digits[i],
                          style: AppTypography.label.copyWith(
                            color: t.onSurface,
                            height: 1,
                          ),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 20, height: 20),
                        ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
