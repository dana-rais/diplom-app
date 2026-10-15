import 'package:flutter/material.dart';

import 'help_bar.dart';

/// «Повторить» (restarts the step with a fresh scene).
class RepeatButton extends StatelessWidget {
  const RepeatButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) => HelpButtonBody(
    label: label,
    icon: Icons.refresh,
    compact: compact,
    onPressed: onPressed,
  );
}
