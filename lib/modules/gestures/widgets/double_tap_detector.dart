import 'dart:async';

import 'package:flutter/widgets.dart';

import 'scene_kit.dart';

/// Tolerant double-tap detector built on raw pointers (no `onDoubleTap`, so a
/// single tap is never delayed). The first tap calls [onFirstTap]; a second
/// tap within [maxGap] and [maxDistance] of it calls [onDoubleTap], on
/// pointer-up.
class DoubleTapDetector extends StatefulWidget {
  const DoubleTapDetector({
    super.key,
    required this.onFirstTap,
    required this.onDoubleTap,
    required this.child,
    this.maxGap = const Duration(milliseconds: 600),
    this.maxDistance = 40,
  });

  final VoidCallback onFirstTap;
  final VoidCallback onDoubleTap;
  final Duration maxGap;
  final double maxDistance;
  final Widget child;

  @override
  State<DoubleTapDetector> createState() => _DoubleTapDetectorState();
}

class _DoubleTapDetectorState extends State<DoubleTapDetector> {
  Offset? _down;
  Offset? _firstUp;
  Timer? _timer;

  void _forget() {
    _timer?.cancel();
    _timer = null;
    _firstUp = null;
  }

  void _up(PointerUpEvent e) {
    final down = _down;
    _down = null;
    if (down == null || (e.position - down).distance > kTapSlop) return;
    final first = _firstUp;
    if (first != null && (e.position - first).distance <= widget.maxDistance) {
      _forget();
      widget.onDoubleTap();
      return;
    }
    _forget();
    _firstUp = e.position;
    _timer = Timer(widget.maxGap, _forget);
    widget.onFirstTap();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (e) => _down = e.position,
    onPointerUp: _up,
    onPointerCancel: (_) => _down = null,
    child: widget.child,
  );
}
