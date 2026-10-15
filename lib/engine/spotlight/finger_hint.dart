import 'package:flutter/material.dart';

import '../../core/content/actions.dart';
import '../../core/theme/app_tokens.dart';
import '../engine_texts.dart';

/// Size of the finger icon; its tip is at ([tipDx], [tipDy]) inside.
const double kFingerSize = 56;
const double kFingerTipDx = 20;
const double kFingerTipDy = 6;

/// A pointing hand drawn in code. With [animate] it plays 3 cycles of a
/// gesture-specific motion and stops; otherwise it is static (reduce-motion).
class FingerHint extends StatefulWidget {
  const FingerHint({super.key, required this.kind, required this.animate});

  final GestureKind kind;
  final bool animate;

  @override
  State<FingerHint> createState() => _FingerHintState();
}

class _FingerHintState extends State<FingerHint>
    with SingleTickerProviderStateMixin {
  static const _cycles = 3;
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _c = AnimationController(vsync: this, duration: AppSizes.pulse)
        ..repeat(count: _cycles);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  Offset _offset(double v) {
    const d = 36.0;
    final s = Curves.easeInOut.transform(v);
    return switch (widget.kind) {
      GestureKind.swipeLeft => Offset(d * (0.5 - s), 0),
      GestureKind.swipeRight => Offset(d * (s - 0.5), 0),
      GestureKind.swipeUp || GestureKind.scroll => Offset(0, d * (0.5 - s)),
      GestureKind.swipeDown => Offset(0, d * (s - 0.5)),
      GestureKind.drag => Offset(d * (s - 0.5), d * (s - 0.5)),
      _ => Offset(0, 6 * (v < 0.5 ? v * 2 : 2 - v * 2)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final icon = Semantics(
      image: true,
      label: context.et(EngineTexts.fingerLabel),
      child: const Icon(
        Icons.touch_app,
        size: kFingerSize,
        color: Colors.white,
        shadows: [Shadow(color: Colors.black, blurRadius: 6)],
      ),
    );
    final c = _c;
    if (c == null) return icon;
    return AnimatedBuilder(
      animation: c,
      child: icon,
      builder: (_, child) =>
          Transform.translate(offset: _offset(c.value), child: child),
    );
  }
}
