import 'package:flutter/material.dart';

import '../../core/content/actions.dart';
import '../../core/content/lesson.dart';
import '../../core/sim_api/target_registry.dart';
import '../../core/theme/app_tokens.dart';
import '../lesson_controller.dart';
import '../spotlight/spotlight_overlay.dart';
import 'success_card.dart';

/// What [StepStage] hands to its content.
class StageHandles {
  const StageHandles({
    required this.registry,
    required this.onScroll,
    required this.scroll,
    required this.viewportKey,
  });

  final TargetRegistry registry;

  /// Forward scene scroll notifications here (re-arms rect tracking).
  final VoidCallback onScroll;

  /// For presentations whose content scrolls (panel, explainer).
  final ScrollController scroll;

  /// Put on the box that clips the scrolling content.
  final GlobalKey viewportKey;
}

/// The stage of one step: the scene content, the spotlight overlay (help
/// levels 2-3) and the success card anchored at the bottom. Owns the
/// `TargetRegistry`; a new stage (keyed by step) means a new registry.
class StepStage extends StatefulWidget {
  const StepStage({
    super.key,
    required this.controller,
    required this.content,
    this.dim = true,
  });

  final LessonController controller;
  final Widget Function(BuildContext context, StageHandles handles) content;

  /// Dim the surroundings of the target (simulator frame only).
  final bool dim;

  @override
  State<StepStage> createState() => _StepStageState();
}

class _StepStageState extends State<StepStage> {
  final TargetRegistry _registry = TargetRegistry();
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  final ScrollController _scroll = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  late int _lastLevel;

  LessonController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _lastLevel = _c.helpLevel;
  }

  @override
  void didUpdateWidget(StepStage old) {
    super.didUpdateWidget(old);
    if (_c.helpLevel != _lastLevel) {
      _lastLevel = _c.helpLevel;
      if (_lastLevel >= 2 &&
          _c.step.presentation == StepPresentation.panel &&
          _c.accepting) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _ensureVisible());
      }
    }
  }

  /// R6: scrolls the panel body so the target is in view (once per level
  /// change). A target taller than the viewport is aligned to its top.
  void _ensureVisible() {
    if (!mounted || !_scroll.hasClients) return;
    final box = _viewportKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final t = resolveSpotlightTarget(
      _c.step,
      _registry,
      box,
      requireVisible: false,
    );
    if (t == null || t.id == kPanelActionTarget) return;
    final r = _registry.rectOf(t.id, box);
    if (r == null) return;
    final h = box.size.height;
    double delta = 0;
    if (r.height >= h - 24) {
      delta = r.top - 12;
    } else if (r.top < 12) {
      delta = r.top - 12;
    } else if (r.bottom > h - 12) {
      delta = r.bottom - h + 12;
    }
    if (delta.abs() < 1) return;
    final pos = _scroll.position;
    final to = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if (to == pos.pixels) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(
        to,
        duration: AppSizes.motion,
        curve: AppSizes.motionCurve,
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _tick.dispose();
    _registry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _c.step;
    final handles = StageHandles(
      registry: _registry,
      onScroll: () => _tick.value++,
      scroll: _scroll,
      viewportKey: _viewportKey,
    );
    final showSuccard =
        _c.status == StepStatus.success &&
        !step.autoAdvance &&
        step.presentation != StepPresentation.explainer;
    final spotlight =
        _c.accepting && step.presentation != StepPresentation.explainer;
    return LayoutBuilder(
      builder: (context, cons) => Stack(
        fit: StackFit.expand,
        children: [
          widget.content(context, handles),
          if (spotlight)
            SpotlightOverlay(
              step: step,
              registry: _registry,
              helpLevel: _c.helpLevel,
              restartToken:
                  '${_c.sceneGeneration}-${_c.helpLevel}-${_c.hintPulse}',
              tick: _tick,
              dim: widget.dim,
            ),
          if (showSuccard)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: cons.maxHeight),
                child: SuccessCard(onNext: _c.next),
              ),
            ),
        ],
      ),
    );
  }
}
