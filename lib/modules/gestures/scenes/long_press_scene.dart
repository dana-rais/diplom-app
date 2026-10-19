import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/sim_api/target_registry.dart';
import 'package:kadam/core/theme/app_tokens.dart';

import '../widgets/scene_kit.dart';

/// How long the ring takes to fill while the finger is held.
const kLongPressFill = Duration(milliseconds: 1200);

/// A circle (id `circle`) with a fill ring that grows while it is held; a
/// visual response, not a timer. Pointer-down reports `progress`; releasing
/// after the ring is full reports `longPress`, releasing early reports a plain
/// `tap` (a soft miss). With [decoy] an outlined circle (`decoy`) reports `tap`.
class LongPressFillScene extends SceneSpec {
  const LongPressFillScene({this.diameter = 96, this.decoy = false});

  final double diameter;
  final bool decoy;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _LongPressFill(spec: this, ctx: ctx);
}

class _LongPressFill extends StatefulWidget {
  const _LongPressFill({required this.spec, required this.ctx});

  final LongPressFillScene spec;
  final SceneContext ctx;

  @override
  State<_LongPressFill> createState() => _LongPressFillState();
}

class _LongPressFillState extends State<_LongPressFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: kLongPressFill,
    // The hold time is part of the lesson, so reduce-motion must not skip it.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((_) => setState(() {}));

  static const _label = LocalizedText(
    kk: 'Ұстап тұратын шеңбер',
    ru: 'Круг для удержания',
  );
  static const _decoyLabel = LocalizedText(kk: 'Бос шеңбер', ru: 'Пустой круг');
  static const _hold = LocalizedText(kk: 'Ұстап тұрыңыз', ru: 'Держите палец');
  static const _release = LocalizedText(kk: 'Жіберіңіз', ru: 'Отпустите');

  SceneContext get ctx => widget.ctx;

  void _down(PointerDownEvent e) {
    _fill.forward(from: 0);
    ctx.report(const UserAction('circle', GestureKind.progress));
  }

  void _up(PointerUpEvent e) {
    final full = _fill.isCompleted;
    _fill.reset();
    ctx.report(
      UserAction('circle', full ? GestureKind.longPress : GestureKind.tap),
    );
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = widget.spec.diameter;
    final full = _fill.isCompleted;
    final circle = SimTarget(
      key: const ValueKey('circle'),
      id: 'circle',
      shape: TargetShape.circle,
      child: Semantics(
        button: true,
        label: ctx.t(_label),
        onLongPress: () =>
            ctx.report(const UserAction('circle', GestureKind.longPress)),
        excludeSemantics: true,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerUp: _up,
          onPointerCancel: (_) => _fill.reset(),
          child: AnimatedBuilder(
            animation: _fill,
            builder: (_, _) => CustomPaint(
              key: const ValueKey('circle_shape'),
              size: Size.square(d),
              painter: _RingPainter(
                progress: _fill.value,
                track: t.primaryContainer,
                outline: t.primary,
                fill: t.primary,
              ),
            ),
          ),
        ),
      ),
    );
    Widget? decoy;
    if (widget.spec.decoy) {
      void onTap() => ctx.report(const UserAction('decoy', GestureKind.tap));
      decoy = Semantics(
        button: true,
        label: ctx.t(_decoyLabel),
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('decoy'),
          onTap: onTap,
          child: Container(
            width: d,
            height: d,
            decoration: circleDecoration(t, decoy: true),
          ),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSizes.gap,
            runSpacing: AppSizes.gap,
            children: [circle, ?decoy],
          ),
          const SizedBox(height: AppSizes.s8),
          SceneCaption(ctx.t(full ? _release : _hold), bold: full),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.track,
    required this.outline,
    required this.fill,
  });

  final double progress;
  final Color track, outline, fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = track);
    canvas.drawCircle(
      c,
      r - 1.5,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    if (progress >= 1) {
      canvas.drawCircle(c, r, Paint()..color = fill);
    } else if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 8),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.outline != outline ||
      old.fill != fill;
}
