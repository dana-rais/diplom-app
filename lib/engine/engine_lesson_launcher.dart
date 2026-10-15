import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app/lesson_launcher.dart';
import '../core/content/catalog.dart';
import 'lesson_screen.dart';

/// Opens lessons in the engine's `LessonScreen` (pushed on the nearest
/// Navigator). An unknown lesson id is ignored.
class EngineLessonLauncher implements LessonLauncher {
  const EngineLessonLauncher();

  @override
  Future<void> openLesson(
    BuildContext context,
    String lessonId, {
    bool resume = true,
  }) async {
    final catalog = context.read<ModuleCatalog>();
    if (catalog.lessonById(lessonId) == null ||
        catalog.moduleOfLesson(lessonId) == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(lessonId: lessonId, resume: resume),
      ),
    );
  }
}
