import 'package:flutter/widgets.dart';
import 'package:kadam/core/content/actions.dart';

import 'scene_kit.dart';

/// Raw-pointer swipe detector. Reports on pointer-up: [onSwipe] with the
/// dominant direction when the finger travelled at least [kSwipeDistance],
/// otherwise [onShort] (a tap or a too-short drag). [onStart] fires once when
/// the finger starts moving and [onMove] follows it with the total offset.
class SwipeDetector extends StatefulWidget {
  const SwipeDetector({
    super.key,
    required this.onSwipe,
    required this.onShort,
    required this.child,
    this.onStart,
    this.onMove,
  });

  final void Function(GestureKind kind) onSwipe;
  final VoidCallback onShort;
  final VoidCallback? onStart;
  final void Function(Offset total)? onMove;
  final Widget child;

  @override
  State<SwipeDetector> createState() => _SwipeDetectorState();
}

class _SwipeDetectorState extends State<SwipeDetector> {
  int? _pointer;
  Offset _origin = Offset.zero;
  bool _started = false;

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    _origin = e.position;
    _started = false;
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final total = e.position - _origin;
    if (!_started && total.distance > kTapSlop) {
      _started = true;
      widget.onStart?.call();
    }
    if (_started) widget.onMove?.call(total);
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    final total = e.position - _origin;
    _pointer = null;
    widget.onMove?.call(Offset.zero);
    final horizontal = total.dx.abs() >= total.dy.abs();
    final length = horizontal ? total.dx.abs() : total.dy.abs();
    if (length < kSwipeDistance) {
      widget.onShort();
    } else if (horizontal) {
      widget.onSwipe(
        total.dx < 0 ? GestureKind.swipeLeft : GestureKind.swipeRight,
      );
    } else {
      widget.onSwipe(
        total.dy < 0 ? GestureKind.swipeUp : GestureKind.swipeDown,
      );
    }
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    widget.onMove?.call(Offset.zero);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: _cancel,
    child: widget.child,
  );
}
