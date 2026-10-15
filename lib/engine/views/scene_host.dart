import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app/language_of.dart';
import '../../core/app/text_scale.dart';
import '../../core/content/actions.dart';
import '../../core/content/lesson.dart';
import '../../core/content/localized_text.dart';
import '../../core/sim_api/scene_context.dart';
import '../../core/sim_api/simulator_frame.dart';
import '../../core/sim_api/target_registry.dart';
import '../engine_scene_context.dart';
import '../engine_texts.dart';
import '../lesson_controller.dart';

const double kTapSlop = 18;
const Duration kTapMaxDuration = Duration(milliseconds: 500);
const Duration kMissDelay = Duration(milliseconds: 350);

/// Builds the current step's scene with `SceneScope`, `TargetScope` and the 1.5
/// text clamp, keyed per lesson / step / repeat so State never leaks between
/// steps that use the same scene type. [framed] wraps it in the
/// `SimulatorFrame` (the box it is given is the scene contract box).
///
/// R4: in the simulator presentation, a quick tap (<18 dp, <500 ms) that is
/// not followed by any report within 350 ms becomes
/// `UserAction(kBackgroundTarget, tap)`. Pointer activity restarts the idle
/// timer.
class SceneHost extends StatefulWidget {
  const SceneHost({
    super.key,
    required this.controller,
    required this.registry,
    required this.framed,
    this.onScroll,
  });

  final LessonController controller;
  final TargetRegistry registry;
  final bool framed;

  /// Called on every `ScrollNotification` from the scene (re-arms rect tracking).
  final VoidCallback? onScroll;

  @override
  State<SceneHost> createState() => _SceneHostState();
}

class _SceneHostState extends State<SceneHost> {
  EngineSceneContext? _ctx;
  String? _ctxKey;
  int _reports = 0;
  int _seenAtDown = 0;
  int? _pointer;
  bool _invalid = false;
  bool _tooLong = false;
  Offset _down = Offset.zero;
  Timer? _longTimer;
  Timer? _missTimer;

  LessonController get _c => widget.controller;

  @override
  void didUpdateWidget(SceneHost old) {
    super.didUpdateWidget(old);
    if (_c.status != StepStatus.awaiting && _c.status != StepStatus.almost) {
      _cancelMiss();
    }
  }

  @override
  void dispose() {
    _cancelMiss();
    super.dispose();
  }

  void _cancelMiss() {
    _longTimer?.cancel();
    _missTimer?.cancel();
    _longTimer = _missTimer = null;
    _pointer = null;
  }

  bool get _detectorActive =>
      widget.framed &&
      _c.step.presentation == StepPresentation.simulator &&
      _c.phase == LessonPhase.step &&
      _c.accepting &&
      !_c.paused;

  void _onDown(PointerDownEvent e) {
    if (_pointer != null) {
      _invalid = true; // multi-touch is never a tap
      return;
    }
    _pointer = e.pointer;
    _invalid = false;
    _tooLong = false;
    _down = e.position;
    _seenAtDown = _reports;
    _missTimer?.cancel();
    _longTimer?.cancel();
    _longTimer = Timer(kTapMaxDuration, () => _tooLong = true);
    _c.onUserActivity();
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer == _pointer && (e.position - _down).distance >= kTapSlop) {
      _invalid = true;
    }
  }

  void _onUp(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _longTimer?.cancel();
    final tap =
        !_invalid && !_tooLong && (e.position - _down).distance < kTapSlop;
    _pointer = null;
    _c.onUserActivity();
    if (tap && _detectorActive) {
      _missTimer?.cancel();
      _missTimer = Timer(kMissDelay, _fireMiss);
    }
  }

  void _onCancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _longTimer?.cancel();
    _pointer = null;
  }

  void _fireMiss() {
    _missTimer = null;
    if (!mounted || !_detectorActive || _reports != _seenAtDown) return;
    _c.report(const UserAction(kBackgroundTarget, GestureKind.tap));
  }

  EngineSceneContext _context(AppLanguage lang) {
    final step = _c.step;
    final key = '${_c.lesson.id}/${step.id}#${_c.sceneGeneration}';
    var ctx = _ctx;
    if (ctx == null || _ctxKey != key) {
      ctx = EngineSceneContext(
        controller: _c,
        step: step,
        generation: _c.sceneGeneration,
        language: lang,
        onReport: () => _reports++,
      );
      _ctx = ctx;
      _ctxKey = key;
    }
    ctx.language = lang;
    return ctx;
  }

  @override
  Widget build(BuildContext context) {
    final step = _c.step;
    final ctx = _context(context.appLanguage);
    Widget scene = KeyedSubtree(
      key: ValueKey('${_c.lesson.id}/${step.id}#${_c.sceneGeneration}'),
      child: Builder(builder: (c) => step.scene.build(c, ctx)),
    );
    if (widget.framed) {
      scene = SimulatorFrame(badge: step.badge, child: scene);
    }
    scene = SceneScope(
      sceneContext: ctx,
      child: TargetScope(
        registry: widget.registry,
        child: ChromeScale(child: scene),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.et(EngineTexts.sceneLabel),
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) {
          widget.onScroll?.call();
          return false;
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onDown,
          onPointerMove: _onMove,
          onPointerUp: _onUp,
          onPointerCancel: _onCancel,
          child: AbsorbPointer(
            absorbing: _c.status == StepStatus.success,
            child: scene,
          ),
        ),
      ),
    );
  }
}
