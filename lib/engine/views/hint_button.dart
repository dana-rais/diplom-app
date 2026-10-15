import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import 'help_bar.dart';

/// «Подсказка» (cream button with a bulb).
class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return HelpButtonBody(
      label: label,
      icon: Icons.lightbulb_outline,
      compact: compact,
      onPressed: onPressed,
      background: t.neutralFeedback,
      border: t.neutralBorder,
    );
  }
}
