import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/audio/feedback_service.dart';
import '../core/audio/voice_service.dart';
import '../core/content/catalog.dart';
import '../core/progress/progress_controller.dart';
import '../core/settings/settings_controller.dart';
import '../core/widgets/confirm_dialog.dart';
import '../l10n/generated/app_localizations.dart';
import 'lesson_controller.dart';
import 'views/intro_view.dart';
import 'views/step_view.dart';
import 'views/summary_view.dart';

/// One lesson run: intro -> steps -> summary, with the exit flow.
/// Must be below `AppScope` (the launcher pushes it there).
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lessonId, this.resume = true});

  final String lessonId;
  final bool resume;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final LessonController _controller;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    final catalog = context.read<ModuleCatalog>();
    final lesson = catalog.lessonById(widget.lessonId)!;
    final module = catalog.moduleOfLesson(widget.lessonId)!;
    _controller = LessonController(
      lesson: lesson,
      module: module,
      catalog: catalog,
      progress: context.read<ProgressController>(),
      voice: context.read<VoiceService>(),
      feedback: context.read<FeedbackService>(),
      settings: context.read<SettingsController>(),
    )..start(resume: widget.resume);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// «Назад» / system back in a step: confirm, save, leave.
  Future<void> _requestExit() async {
    if (_dialogOpen) return;
    final c = _controller;
    if (c.phase != LessonPhase.step) {
      Navigator.of(context).maybePop();
      return;
    }
    final l = AppLocalizations.of(context);
    _dialogOpen = true;
    c.setPaused(true);
    final leave = await ConfirmDialog.show(
      context,
      title: l.exitTitle,
      body: l.exitBody,
      safeLabel: l.exitStay,
      confirmLabel: l.exitLeave,
    );
    _dialogOpen = false;
    if (!mounted) return;
    if (leave) {
      await c.saveForExit();
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      c.setPaused(false);
    }
  }

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  void _afterSummary() {
    final next = _controller.catalog.nextLessonAfter(widget.lessonId);
    final nav = Navigator.of(context);
    if (next == null) {
      nav.pop();
    } else {
      nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LessonScreen(lessonId: next, resume: false),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final c = _controller;
      return PopScope(
        canPop: c.phase != LessonPhase.step,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _requestExit();
        },
        child: Scaffold(
          body: SafeArea(
            child: switch (c.phase) {
              LessonPhase.intro => IntroView(
                controller: c,
                onBack: _requestExit,
              ),
              LessonPhase.step => StepView(controller: c, onBack: _requestExit),
              LessonPhase.summary => SummaryView(
                controller: c,
                onHome: _home,
                onNext: _afterSummary,
              ),
            },
          ),
        ),
      );
    },
  );
}
