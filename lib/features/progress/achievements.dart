import 'package:flutter/material.dart';

import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

/// Calm, derived achievements: no points, no streaks, nothing is ever lost.
enum Achievement {
  firstLesson,
  gesturesDone,
  firstCall,
  firstPayment,
  scamShield;

  String title(AppLocalizations l) => switch (this) {
    firstLesson => l.achFirstLessonTitle,
    gesturesDone => l.achGesturesDoneTitle,
    firstCall => l.achFirstCallTitle,
    firstPayment => l.achFirstPaymentTitle,
    scamShield => l.achScamShieldTitle,
  };

  String body(AppLocalizations l) => switch (this) {
    firstLesson => l.achFirstLessonBody,
    gesturesDone => l.achGesturesDoneBody,
    firstCall => l.achFirstCallBody,
    firstPayment => l.achFirstPaymentBody,
    scamShield => l.achScamShieldBody,
  };

  IconData get iconData => switch (this) {
    firstLesson => Icons.flag,
    gesturesDone => Icons.pan_tool_alt,
    firstCall => Icons.call,
    firstPayment => Icons.payments,
    scamShield => Icons.shield,
  };
}

/// Which achievements are earned, given [isDone] for lesson ids.
Set<Achievement> earnedAchievements(
  ModuleCatalog catalog,
  bool Function(String lessonId) isDone,
) {
  bool moduleDone(String id) {
    final m = catalog.modules.where((m) => m.id == id).firstOrNull;
    return m != null &&
        m.lessons.isNotEmpty &&
        m.lessons.every((x) => isDone(x.id));
  }

  return {
    if (catalog.allLessons.any((x) => isDone(x.id))) Achievement.firstLesson,
    if (moduleDone('gestures')) Achievement.gesturesDone,
    if (isDone('messenger.call_contact')) Achievement.firstCall,
    if (isDone('govbank.pay_utilities')) Achievement.firstPayment,
    if (moduleDone('cyber')) Achievement.scamShield,
  };
}
