import 'package:flutter/material.dart';

import 'package:kadam/core/theme/app_tokens.dart';

/// A choice tile (language, text size, theme, speed). Selected = tinted
/// background plus a thicker primary border; announced as selected.
class SelectableTile extends StatelessWidget {
  const SelectableTile({
    super.key,
    required this.child,
    required this.selected,
    required this.onTap,
    required this.semanticsLabel,
    this.minHeight = AppSizes.tapMain,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSizes.s12,
      vertical: AppSizes.s8,
    ),
  });

  final Widget child;
  final bool selected;
  final VoidCallback onTap;

  /// Screen-reader label (the visible content may be a glyph or a swatch).
  final String semanticsLabel;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? t.primaryContainer : t.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? t.primary : t.cardBorder,
            width: selected ? 3 : AppSizes.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: selected ? t.onPrimaryContainer : t.onSurface,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
