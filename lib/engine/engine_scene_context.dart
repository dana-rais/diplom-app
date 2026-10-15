import '../core/content/actions.dart';
import '../core/content/lesson.dart';
import '../core/content/localized_text.dart';
import '../core/sim_api/scene_context.dart';
import 'lesson_controller.dart';

/// The scene's view of the engine. Bound to one step instance: reports from a
/// scene that is no longer current (step changed, «Повторить») are dropped.
class EngineSceneContext extends SceneContext {
  EngineSceneContext({
    required this.controller,
    required this.step,
    required this.generation,
    required this.language,
    this.onReport,
  });

  final LessonController controller;
  final int generation;

  /// Called for every report, even a dropped one (miss detector, R4).
  final void Function()? onReport;

  @override
  final LessonStep step;
  @override
  AppLanguage language;

  @override
  Lesson get lesson => controller.lesson;

  @override
  int get helpLevel => controller.helpLevel;

  bool get _current =>
      controller.phase == LessonPhase.step &&
      controller.step.id == step.id &&
      controller.sceneGeneration == generation;

  @override
  void report(UserAction a) {
    onReport?.call();
    if (_current) controller.report(a);
  }

  @override
  String? data(String k) => controller.data(k);

  @override
  void setData(String k, String v) => controller.setData(k, v);

  @override
  void markStruggle() => controller.markStruggle(stepId: step.id);

  @override
  void playVoice(String key) => controller.voice.play(key);
}
