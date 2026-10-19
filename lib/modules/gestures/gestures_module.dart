import 'package:flutter/material.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';

import 'lessons/double_tap_lesson.dart';
import 'lessons/drag_lesson.dart';
import 'lessons/long_press_lesson.dart';
import 'lessons/pinch_zoom_lesson.dart';
import 'lessons/scroll_lesson.dart';
import 'lessons/swipe_lesson.dart';
import 'lessons/tap_lesson.dart';

/// Module 1: basic touch-screen gestures, 7 lessons.
final LearningModule gesturesModule = LearningModule(
  id: 'gestures',
  title: const LocalizedText(kk: 'Негізгі қимылдар', ru: 'Базовые жесты'),
  shortTitle: const LocalizedText(kk: 'Қимылдар', ru: 'Жесты'),
  description: const LocalizedText(
    kk: 'Басу, сырғыту, айналдыру, үлкейту және сүйреу',
    ru: 'Нажатия, свайпы, прокрутка, зум и перетаскивание',
  ),
  icon: Icons.touch_app,
  lessons: const [
    tapLesson,
    doubleTapLesson,
    longPressLesson,
    swipeLesson,
    scrollLesson,
    pinchZoomLesson,
    dragLesson,
  ],
);
