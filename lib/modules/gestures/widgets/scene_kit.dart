import 'package:flutter/material.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

/// Pointer must travel less than this to count as a tap (dp).
const double kTapSlop = 18;

/// Minimum travel of a swipe or a scroll to be reported as such (dp).
const double kSwipeDistance = 40;

/// Scene caption: small text on the scene background (>= 4.5:1 in both themes).
class SceneCaption extends StatelessWidget {
  const SceneCaption(this.text, {super.key, this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.small.copyWith(
        color: context.tokens.onSurface,
        fontFamily: kFontFamily,
        fontWeight: bold ? FontWeight.w700 : null,
      ),
    );
  }
}

/// A filled circle: the thing to hit ([decoy] false) or an outlined look-alike.
BoxDecoration circleDecoration(AppTokens t, {bool decoy = false}) =>
    BoxDecoration(
      shape: BoxShape.circle,
      color: decoy ? t.neutralFeedback : t.primary,
      border: decoy ? Border.all(color: t.neutralBorder, width: 3) : null,
    );

/// Photo-like tile (an icon on a tinted card).
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.icon,
    required this.width,
    required this.height,
  });

  final IconData icon;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: t.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        border: Border.all(color: t.primary, width: 2),
      ),
      child: Icon(icon, size: height * 0.5, color: t.primary),
    );
  }
}
