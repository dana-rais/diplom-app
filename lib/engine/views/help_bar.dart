import 'package:flutter/material.dart';

import '../../core/app/text_scale.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/generated/app_localizations.dart';
import 'hint_button.dart';
import 'repeat_button.dart';

/// «Подсказка» + «Повторить». Always on exercise steps. Labels are one line
/// each (FittedBox); compact mode stacks the icon above the label.
class HelpBar extends StatelessWidget {
  const HelpBar({
    super.key,
    required this.compact,
    required this.onHint,
    required this.onRepeat,
  });

  final bool compact;
  final VoidCallback onHint, onRepeat;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: kLargeTextScale,
      child: Row(
        children: [
          Expanded(
            child: HintButton(
              label: l.hint,
              compact: compact,
              onPressed: onHint,
            ),
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: RepeatButton(
              label: l.repeat,
              compact: compact,
              onPressed: onRepeat,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared body of the two help buttons.
class HelpButtonBody extends StatelessWidget {
  const HelpButtonBody({
    super.key,
    required this.label,
    required this.icon,
    required this.compact,
    required this.onPressed,
    this.background,
    this.border,
  });

  final String label;
  final IconData icon;
  final bool compact;
  final VoidCallback onPressed;
  final Color? background, border;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Text(
      label,
      softWrap: false,
      style: AppTypography.badge.copyWith(color: t.onSurface),
    );
    final iconW = Icon(icon, size: 24, color: t.onSurface);
    final content = compact
        ? Column(mainAxisSize: MainAxisSize.min, children: [iconW, text])
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconW,
              const SizedBox(width: AppSizes.s8),
              text,
            ],
          );
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizes.tapMain, AppSizes.tapMain),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        backgroundColor: background ?? t.card,
        side: BorderSide(color: border ?? t.onSurface, width: AppSizes.outline),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: content),
    );
  }
}
