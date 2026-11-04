import 'package:flutter/material.dart';

import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/theme/app_tokens.dart';

/// Lays [children] side by side, or stacked once text is larger than 1.2 so
/// labels never break inside a word.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({super.key, required this.children, this.forceRow = false});

  final List<Widget> children;

  /// For tiles with a fixed-size glyph rather than words.
  final bool forceRow;

  @override
  Widget build(BuildContext context) {
    final stacked = !forceRow && linearTextScaleOf(context) > 1.2;
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSizes.gap),
            children[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSizes.gap),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}
