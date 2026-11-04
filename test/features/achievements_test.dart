import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/content/module.dart';
import 'package:kadam/features/progress/achievements.dart';
import 'package:flutter/material.dart';

import '../support/support.dart';

LearningModule _module(String id, List<String> lessonIds) {
  final base = testCatalog().modules.first;
  return LearningModule(
    id: id,
    title: base.title,
    shortTitle: base.shortTitle,
    description: base.description,
    icon: Icons.circle,
    lessons: [
      for (final l in lessonIds) stubLesson(stubStep(const TapScene()), id: l),
    ],
  );
}

void main() {
  final catalog = ModuleCatalog([
    _module('gestures', ['gestures.tap', 'gestures.swipe']),
    _module('messenger', ['messenger.call_contact', 'messenger.send_text']),
    _module('govbank', ['govbank.pay_utilities']),
    _module('cyber', ['cyber.a', 'cyber.b']),
  ]);

  Set<Achievement> earned(Set<String> done) =>
      earnedAchievements(catalog, done.contains);

  test('nothing done: nothing earned', () {
    expect(earned({}), isEmpty);
  });

  test('first lesson is any completed lesson', () {
    expect(earned({'cyber.a'}), {Achievement.firstLesson});
  });

  test('gestures_done needs every gestures lesson', () {
    expect(earned({'gestures.tap'}), isNot(contains(Achievement.gesturesDone)));
    expect(
      earned({'gestures.tap', 'gestures.swipe'}),
      contains(Achievement.gesturesDone),
    );
  });

  test('first_call and first_payment follow their lessons', () {
    final e = earned({'messenger.call_contact', 'govbank.pay_utilities'});
    expect(
      e,
      containsAll([
        Achievement.firstLesson,
        Achievement.firstCall,
        Achievement.firstPayment,
      ]),
    );
    expect(e, isNot(contains(Achievement.scamShield)));
  });

  test('scam_shield needs all cyber lessons', () {
    expect(earned({'cyber.a'}), isNot(contains(Achievement.scamShield)));
    expect(earned({'cyber.a', 'cyber.b'}), contains(Achievement.scamShield));
  });

  test('missing modules never earn their achievements', () {
    final c = testCatalog();
    final e = earnedAchievements(c, (id) => c.lessonById(id) != null);
    expect(e, {Achievement.firstLesson});
  });
}
