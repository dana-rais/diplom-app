import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

/// Icon + one-line label button for lesson chrome. The label is single-line
/// and scales down to fit (FittedBox) so a word never breaks (addendum A2);
/// the button keeps its full tap height.
class ChromeButton extends StatelessWidget {
  const ChromeButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  /// Filled (active) instead of outlined.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, softWrap: false),
    );
    const min = Size(AppSizes.tapMain, AppSizes.tapMain);
    return filled
        ? FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(minimumSize: min),
            icon: Icon(icon),
            label: text,
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: text,
          );
  }
}
