import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/progress/progress_controller.dart';

/// Index of the step a saved run of [lesson] resumes at, or null without one.
int? resumeStepIndex(Lesson lesson, ProgressController progress) {
  final p = progress.of(lesson.id);
  if (p == null || p.resumeStep == null || lesson.steps.isEmpty) return null;
  var i = p.resumeStep!;
  final byId = p.resumeStepId == null
      ? -1
      : lesson.steps.indexWhere((s) => s.id == p.resumeStepId);
  if (byId >= 0) i = byId;
  return i.clamp(0, lesson.steps.length - 1);
}
