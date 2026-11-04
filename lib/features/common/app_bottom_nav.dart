import 'package:flutter/material.dart';

import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

/// Home / Мой прогресс / Настройки. Every item has an icon and a word. Text is
/// clamped to 1.5 (ChromeScale) and at large text the short progress label is
/// used with single-line, scale-down labels so no word breaks.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final large = isLargeText(context);
    final labels = [
      l.navHome,
      large ? l.navProgressShort : l.navProgress,
      l.navSettings,
    ];
    const icons = [Icons.home_outlined, Icons.bar_chart, Icons.tune];
    return ChromeScale(
      child: Material(
        color: t.surface,
        shape: Border(
          top: BorderSide(color: t.cardBorder, width: AppSizes.outline),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s4),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: _NavItem(
                      icon: icons[i],
                      label: labels[i],
                      selected: i == currentIndex,
                      scaleDown: large,
                      onTap: () => onSelected(i),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.scaleDown,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected, scaleDown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = selected ? t.onPrimaryContainer : t.onSurface;
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: color);
    final text = scaleDown
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: style, textAlign: TextAlign.center),
          )
        : Text(label, style: style, textAlign: TextAlign.center);
    final radius = BorderRadius.circular(AppSizes.buttonRadius);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? t.primaryContainer : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(color: t.primaryContainerBorder)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapPrimary),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s4,
                vertical: AppSizes.s8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color),
                  const SizedBox(height: AppSizes.s4),
                  text,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
