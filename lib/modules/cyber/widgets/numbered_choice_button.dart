import 'package:flutter/material.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

/// A large answer button with a numbered circle («1  Назвать код»).
///
/// The label wraps (never truncates). The whole card is one button, at least
/// 64 dp tall, and fires on pointer-up (`onTap`).
class NumberedChoiceButton extends StatelessWidget {
  const NumberedChoiceButton({
    super.key,
    required this.number,
    required this.label,
    required this.onPressed,
  });

  final int number;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: '$number. $label',
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: t.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: t.primary, width: AppSizes.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapPrimary),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s12,
                vertical: AppSizes.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$number',
                      style: AppTypography.label.copyWith(color: t.onPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.bodyL.copyWith(
                        color: t.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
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
