import 'package:flutter/material.dart';
import 'package:kadam/core/sim_api/dashed_border.dart';
import 'package:kadam/core/theme/app_typography.dart';

/// A piece of text; when [marker] is set it is outlined with a dashed border
/// and followed by a numbered circle.
class MarkedPart {
  const MarkedPart(this.text, {this.marker});

  final String text;
  final int? marker;
}

/// Running text with dashed «suspicious spot» markers drawn right on it
/// (the visual markers of the cyber breakdown).
class MarkedText extends StatelessWidget {
  const MarkedText({
    super.key,
    required this.parts,
    required this.textColor,
    required this.markerColor,
    required this.markerTextColor,
    required this.markerLabel,
    this.style = AppTypography.body,
  });

  final List<MarkedPart> parts;
  final Color textColor;

  /// Dashed outline and circle fill.
  final Color markerColor;

  /// Digit inside the circle.
  final Color markerTextColor;

  /// Semantics label for marker n (e.g. «Подвох 1»).
  final String Function(int marker) markerLabel;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final base = style.copyWith(color: textColor);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final p in parts)
            if (p.marker == null)
              TextSpan(text: p.text)
            else
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Semantics(
                  label: '${markerLabel(p.marker!)}: ${p.text.trim()}',
                  excludeSemantics: true,
                  child: _Mark(
                    text: p.text.trim(),
                    marker: p.marker!,
                    style: base.copyWith(fontWeight: FontWeight.w700),
                    markerColor: markerColor,
                    markerTextColor: markerTextColor,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.text,
    required this.marker,
    required this.style,
    required this.markerColor,
    required this.markerTextColor,
  });

  final String text;
  final int marker;
  final TextStyle style;
  final Color markerColor, markerTextColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: DashedBorder(
            color: markerColor,
            radius: 8,
            strokeWidth: 2,
            dash: 5,
            gap: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(text, style: style),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: markerColor, shape: BoxShape.circle),
          child: Text(
            '$marker',
            style: AppTypography.badge.copyWith(color: markerTextColor),
          ),
        ),
      ],
    ),
  );
}
