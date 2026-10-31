import 'package:flutter/material.dart';

/// Lays [child] out as a plain column-like block when the height is unbounded
/// (the engine already scrolls explainer/panel bodies) and wraps it in a
/// scroll view when the height is bounded (inside a fixed-size scene frame).
class ScrollIfBounded extends StatelessWidget {
  const ScrollIfBounded({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) =>
        c.hasBoundedHeight ? SingleChildScrollView(child: child) : child,
  );
}
