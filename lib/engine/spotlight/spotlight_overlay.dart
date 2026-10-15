import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/content/actions.dart';
import '../../core/content/lesson.dart';
import '../../core/sim_api/target_registry.dart';
import '../../core/theme/app_tokens.dart';
import '../engine_texts.dart';
import 'finger_hint.dart';

typedef SpotlightTarget = ({String id, GestureKind kind});

/// R6: the expected target when it is mounted (and, with [requireVisible],
/// intersects the overlay box); otherwise `hintTargetId`/`hintKind`;
/// otherwise null. `kPanelActionTarget` is returned as is (the instruction
/// panel draws it).
SpotlightTarget? resolveSpotlightTarget(
  LessonStep step,
  TargetRegistry registry,
  RenderBox box, {
  bool requireVisible = true,
}) {
  if (step.expected.targetId == kPanelActionTarget) {
    return (id: kPanelActionTarget, kind: step.expected.kind);
  }
  bool usable(String id) {
    if (!registry.isMounted(id)) return false;
    if (!requireVisible) return true;
    final r = registry.rectOf(id, box);
    return r != null && r.overlaps(Offset.zero & box.size);
  }

  final e = step.expected;
  if (usable(e.targetId)) return (id: e.targetId, kind: e.kind);
  final id = step.hintTargetId ?? e.targetId;
  if (usable(id)) return (id: id, kind: step.hintKind ?? e.kind);
  return null;
}

/// Help levels 2 and 3 on the scene: dim with a hole (optional), highlight
/// ring, and the finger. Ignores pointers. Tracks the target rect with a
/// ticker that stops once the rect has been stable for 2 frames (R7) and is
/// re-armed by [tick], size/metrics changes, registry revisions and prop
/// changes.
class SpotlightOverlay extends StatefulWidget {
  const SpotlightOverlay({
    super.key,
    required this.step,
    required this.registry,
    required this.helpLevel,
    required this.restartToken,
    required this.tick,
    this.dim = true,
  });

  final LessonStep step;
  final TargetRegistry registry;
  final int helpLevel;

  /// Changes whenever the pulse/finger must replay (level, hintPulse, repeat).
  final String restartToken;

  /// Bumped by the scene host on scroll notifications.
  final Listenable tick;
  final bool dim;

  @override
  State<SpotlightOverlay> createState() => _SpotlightOverlayState();
}

class _SpotlightOverlayState extends State<SpotlightOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  SpotlightTarget? _target;
  Rect? _rect;
  Size? _size;
  int _stable = 0;

  bool get _show => widget.helpLevel >= 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.tick.addListener(_arm);
    widget.registry.revision.addListener(_arm);
    _arm();
  }

  @override
  void didUpdateWidget(SpotlightOverlay old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick) {
      old.tick.removeListener(_arm);
      widget.tick.addListener(_arm);
    }
    if (old.registry != widget.registry) {
      old.registry.revision.removeListener(_arm);
      widget.registry.revision.addListener(_arm);
    }
    if (old.helpLevel != widget.helpLevel ||
        old.restartToken != widget.restartToken ||
        old.step.id != widget.step.id) {
      _arm();
    }
  }

  @override
  void didChangeMetrics() => _arm();

  void _arm() {
    if (!mounted || !_show) return;
    _stable = 0;
    if (!_ticker.isActive) _ticker.start();
  }

  void _onTick(Duration _) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      _ticker.stop();
      return;
    }
    final t = resolveSpotlightTarget(widget.step, widget.registry, box);
    final r = (t == null || t.id == kPanelActionTarget)
        ? null
        : widget.registry.rectOf(t.id, box);
    if (t?.id == _target?.id && t?.kind == _target?.kind && r == _rect) {
      if (++_stable >= 2) _ticker.stop();
      return;
    }
    _stable = 0;
    setState(() {
      _target = t;
      _rect = r;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.tick.removeListener(_arm);
    widget.registry.revision.removeListener(_arm);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest;
        if (_size != size) {
          final first = _size == null;
          _size = size;
          if (!first) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _arm());
          }
        }
        if (!_show || _target?.id == kPanelActionTarget) {
          return const SizedBox.expand();
        }
        final t = context.tokens;
        final animate = !MediaQuery.disableAnimationsOf(context);
        final rect = _rect?.inflate(12);
        final kind = _target?.kind ?? widget.step.expected.kind;
        final circle =
            _target != null &&
            widget.registry.shapeOf(_target!.id) == TargetShape.circle;
        final center = _rect?.center ?? size.center(Offset.zero);
        final tip = Offset(
          center.dx.clamp(0.0, size.width),
          center.dy.clamp(0.0, size.height),
        );
        return IgnorePointer(
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.dim && rect != null)
                  CustomPaint(painter: _DimPainter(rect, circle, t.overlayDim)),
                if (rect != null)
                  Positioned.fromRect(
                    rect: rect,
                    child: _Ring(
                      key: ValueKey('ring-${widget.restartToken}'),
                      circle: circle,
                      color: t.highlight,
                      animate: animate,
                    ),
                  ),
                if (widget.helpLevel >= 3)
                  Positioned(
                    left: tip.dx - kFingerTipDx,
                    top: tip.dy - kFingerTipDy,
                    child: FingerHint(
                      key: ValueKey('finger-${widget.restartToken}'),
                      kind: kind,
                      animate: animate,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DimPainter extends CustomPainter {
  _DimPainter(this.hole, this.circle, this.color);

  final Rect hole;
  final bool circle;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final h = Path();
    if (circle) {
      h.addOval(hole);
    } else {
      h.addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(20)));
    }
    canvas.drawPath(
      Path.combine(PathOperation.difference, full, h),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DimPainter o) =>
      o.hole != hole || o.circle != circle || o.color != color;
}

/// 4 dp highlight ring; with motion it pulses for 3 cycles, then rests.
class _Ring extends StatefulWidget {
  const _Ring({
    super.key,
    required this.circle,
    required this.color,
    required this.animate,
  });

  final bool circle;
  final Color color;
  final bool animate;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _c = AnimationController(vsync: this, duration: AppSizes.pulse)
        ..repeat(count: 3);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  BoxDecoration _deco(double w, double a) => BoxDecoration(
    shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: widget.circle ? null : BorderRadius.circular(20),
    border: Border.all(
      color: widget.color.withValues(alpha: a),
      width: w,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final label = context.et(EngineTexts.highlightLabel);
    final base = Semantics(
      label: label,
      child: DecoratedBox(decoration: _deco(4, 1)),
    );
    final c = _c;
    if (c == null) return base;
    return AnimatedBuilder(
      animation: c,
      child: base,
      builder: (_, child) => Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            left: -12 * c.value,
            top: -12 * c.value,
            right: -12 * c.value,
            bottom: -12 * c.value,
            child: DecoratedBox(decoration: _deco(2, 1 - c.value)),
          ),
          child!,
        ],
      ),
    );
  }
}
