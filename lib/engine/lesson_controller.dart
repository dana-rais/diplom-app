import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/audio/feedback_service.dart';
import '../core/audio/voice_service.dart';
import '../core/content/actions.dart';
import '../core/content/catalog.dart';
import '../core/content/lesson.dart';
import '../core/content/module.dart';
import '../core/content/voice_keys.dart';
import '../core/progress/lesson_progress.dart';
import '../core/progress/progress_controller.dart';
import '../core/settings/settings_controller.dart';

enum LessonPhase { intro, step, summary }

/// `accepting` = [awaiting] or [almost].
enum StepStatus { awaiting, almost, success }

/// Runtime of one lesson run: phases, step matching, help escalation (R1-R3),
/// progress persistence. Pure logic, no widgets.
class LessonController extends ChangeNotifier with WidgetsBindingObserver {
  LessonController({
    required this.lesson,
    required this.module,
    required this.catalog,
    required this.progress,
    required this.voice,
    required this.feedback,
    required this.settings,
    this.idleTimeout = const Duration(seconds: 15),
    this.missesToEscalate = 2,
  }) {
    WidgetsBinding.instance.addObserver(this);
  }

  final Lesson lesson;
  final LearningModule module;
  final ModuleCatalog catalog;
  final ProgressController progress;
  final VoiceService voice;
  final FeedbackService feedback;
  final SettingsController settings;
  final Duration idleTimeout;
  final int missesToEscalate;

  LessonPhase phase = LessonPhase.intro;
  int stepIndex = 0;
  StepStatus status = StepStatus.awaiting;
  int helpLevel = 1;

  /// Bumped by «Повторить» / restart: a fresh scene instance.
  int sceneGeneration = 0;

  /// Bumped by «Подсказка» at level 3 (replays the pulse and the finger).
  int hintPulse = 0;

  /// Misses since the step was entered / repeated.
  int missCount = 0;

  bool _paused = false;
  bool _backgrounded = false;
  bool _disposed = false;
  bool _persistQueued = false;
  Timer? _idle;
  Map<String, String> _data = {};
  Map<String, StepRecord> _records = {};

  LessonStep get step => lesson.steps[stepIndex];
  bool get accepting =>
      status == StepStatus.awaiting || status == StepStatus.almost;
  bool get paused => _paused;
  Map<String, StepRecord> get records => Map.unmodifiable(_records);
  Map<String, String> get runData => Map.unmodifiable(_data);
  String? data(String k) => _data[k];

  bool get _isExplainer => step.presentation == StepPresentation.explainer;
  bool get _canAct => !_disposed && phase == LessonPhase.step && accepting;

  /// R1: nothing is accepted unless the step is accepting and not paused.
  bool get _canReport => _canAct && !_paused;

  bool get _idleEligible => _canReport && !_backgrounded && !_isExplainer;

  /// Starts at the saved step (with its data) or at the intro.
  void start({bool resume = true}) {
    final p = progress.of(lesson.id);
    if (resume && p != null && p.resumeStep != null) {
      _data = {...p.data};
      _records = {...p.steps};
      var i = p.resumeStep!;
      final byId = p.resumeStepId == null
          ? -1
          : lesson.steps.indexWhere((s) => s.id == p.resumeStepId);
      if (byId >= 0) i = byId;
      _enterStep(i.clamp(0, lesson.steps.length - 1));
      return;
    }
    _data = {};
    _records = {};
    phase = LessonPhase.intro;
    _autoPlay(introKey(lesson));
    notifyListeners();
  }

  /// Intro -> first step.
  void beginSteps() {
    if (_disposed || phase != LessonPhase.intro) return;
    _enterStep(0);
  }

  /// «Пройти ещё раз»: a fresh run from the first step.
  void restart() {
    if (_disposed) return;
    _data = {};
    _records = {};
    sceneGeneration++;
    _enterStep(0);
  }

  void _enterStep(int i) {
    phase = LessonPhase.step;
    stepIndex = i;
    status = StepStatus.awaiting;
    missCount = 0;
    helpLevel = step.initialHelpLevel.clamp(1, 3);
    final old = _records[step.id] ?? const StepRecord();
    _records[step.id] = old.copyWith(
      maxHelpLevel: math.max(old.maxHelpLevel, helpLevel),
    );
    _stopVoice();
    _autoPlay(stepKey(lesson, step));
    _persistSoon();
    _armIdle();
    notifyListeners();
  }

  /// A scene reports what the user did.
  void report(UserAction a) {
    if (!_canReport) return;
    if (step.expected.matches(a)) {
      _onMatch(a);
    } else if (_isExplainer) {
      return;
    } else if (a.kind == GestureKind.progress) {
      _armIdle();
    } else {
      _onMiss();
    }
  }

  /// Pointer activity inside the scene (restarts the idle timer).
  void onUserActivity() {
    if (_canReport) _armIdle();
  }

  void _onMatch(UserAction a) {
    final s = step;
    if (_isExplainer) {
      _advance();
      return;
    }
    status = StepStatus.success;
    _cancelIdle();
    if (a.kind == GestureKind.choice && a.value != null) {
      _data[s.id] = a.value!;
    }
    _stopVoice();
    unawaited(feedback.success().catchError((Object _) {}));
    _persistSoon();
    if (s.autoAdvance) {
      _advance();
    } else {
      notifyListeners();
    }
  }

  void _onMiss() {
    status = StepStatus.almost;
    missCount++;
    final r = _records[step.id] ?? const StepRecord();
    _records[step.id] = r.copyWith(misses: r.misses + 1);
    if (missCount % missesToEscalate == 0) _raiseLevel();
    _autoPlay(hintKey(lesson, step));
    _persistSoon();
    _armIdle();
    notifyListeners();
  }

  /// Raises the help level by one (max 3). Returns false at the maximum.
  bool _raiseLevel() {
    if (helpLevel >= 3) return false;
    helpLevel++;
    final r = _records[step.id] ?? const StepRecord();
    _records[step.id] = r.copyWith(
      maxHelpLevel: math.max(r.maxHelpLevel, helpLevel),
    );
    return true;
  }

  /// «Подсказка»: +1 level; at level 3 only replays the pulse.
  void requestHint() {
    if (!_canReport || _isExplainer) return;
    if (!_raiseLevel()) hintPulse++;
    _persistSoon();
    _armIdle();
    notifyListeners();
  }

  /// «Повторить»: a fresh scene, back to awaiting. The help level is kept.
  void repeatStep() {
    if (_disposed || phase != LessonPhase.step || _paused) return;
    if (_isExplainer) return;
    sceneGeneration++;
    status = StepStatus.awaiting;
    missCount = 0;
    _stopVoice();
    _armIdle();
    notifyListeners();
  }

  /// Moves on after success (or from an explainer step).
  void next() {
    if (_disposed || phase != LessonPhase.step || _paused) return;
    if (status != StepStatus.success && !_isExplainer) return;
    _advance();
  }

  void _advance() {
    if (stepIndex + 1 < lesson.steps.length) {
      _enterStep(stepIndex + 1);
    } else {
      _finish();
    }
  }

  void _finish() {
    phase = LessonPhase.summary;
    status = StepStatus.awaiting;
    _cancelIdle();
    _stopVoice();
    _background(progress.completeLesson(lesson.id, _records));
    _autoPlay(summaryKey(lesson));
    notifyListeners();
  }

  void setData(String k, String v) {
    _data[k] = v;
    _persistSoon();
  }

  /// Marks a step (default: the current one) as «difficult».
  void markStruggle({String? stepId}) {
    final id = stepId ?? (phase == LessonPhase.step ? step.id : null);
    if (id == null) return;
    final r = _records[id] ?? const StepRecord();
    _records[id] = r.copyWith(struggled: true);
    _persistSoon();
  }

  /// Dialog open (true) / closed (false): stops accepting and the idle timer.
  void setPaused(bool paused) {
    if (_paused == paused) return;
    _paused = paused;
    if (paused) {
      _cancelIdle();
    } else {
      _armIdle();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final away =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
    if (away == _backgrounded) {
      if (state == AppLifecycleState.resumed) _armIdle();
      return;
    }
    _backgrounded = away;
    if (away) {
      _cancelIdle();
    } else {
      _armIdle();
    }
  }

  // --- idle timer (R2) -----------------------------------------------------

  void _armIdle() {
    _cancelIdle();
    if (!_idleEligible || helpLevel >= 3) return;
    _idle = Timer(idleTimeout, _onIdle);
  }

  void _cancelIdle() {
    _idle?.cancel();
    _idle = null;
  }

  void _onIdle() {
    _idle = null;
    if (!_idleEligible) return;
    if (_raiseLevel()) {
      _persistSoon();
      notifyListeners();
    }
    _armIdle();
  }

  // --- persistence / voice ---------------------------------------------------

  /// Deferred so that `ProgressController` listeners never run during a build
  /// (the controller may start inside `initState`).
  void _persistSoon() {
    if (_persistQueued || _disposed) return;
    _persistQueued = true;
    scheduleMicrotask(() {
      _persistQueued = false;
      if (!_disposed && phase == LessonPhase.step) _background(_persistNow());
    });
  }

  Future<void> _persistNow() =>
      progress.saveStep(lesson.id, stepIndex, step.id, _data, _records);

  /// Fire-and-forget that never surfaces a storage failure as an uncaught
  /// async error: the lesson keeps going, the write is simply lost.
  void _background(Future<void> f) {
    unawaited(
      f.catchError((Object e, StackTrace s) {
        debugPrint('LessonController: background save failed: $e');
      }),
    );
  }

  /// Saves the resume point before leaving mid-lesson.
  Future<void> saveForExit() async {
    _cancelIdle();
    if (phase == LessonPhase.step) {
      try {
        await _persistNow();
      } catch (e) {
        debugPrint('LessonController: save on exit failed: $e');
      }
    }
    await voice.stop();
  }

  void _autoPlay(String key) {
    if (settings.value.voiceAutoPlay && voice.isAvailable(key)) {
      unawaited(voice.play(key));
    }
  }

  void _stopVoice() {
    if (voice.playingKey != null) unawaited(voice.stop());
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelIdle();
    WidgetsBinding.instance.removeObserver(this);
    if (voice.playingKey != null) unawaited(voice.stop());
    super.dispose();
  }
}
