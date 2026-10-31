import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';

import 'content/cases.dart';
import 'content/cyber_case.dart';
import 'scenes/breakdown_scene.dart';
import 'scenes/choice_scene.dart';
import 'scenes/situation_scene.dart';
import 'screens/already_gave_code_screen.dart';
import 'screens/memo_screen.dart';

LocalizedText _situationInstruction(CyberKind k) => switch (k) {
  CyberKind.call => const LocalizedText(
    kk: 'Қоңырауды тыңдаңыз. Сіз қалай істер едіңіз?',
    ru: 'Послушайте звонок. Как бы вы поступили?',
  ),
  CyberKind.sms => const LocalizedText(
    kk: 'SMS оқыңыз. Сіз қалай істер едіңіз?',
    ru: 'Прочитайте SMS. Как бы вы поступили?',
  ),
  CyberKind.message => const LocalizedText(
    kk: 'Хабарламаны оқыңыз. Сіз қалай істер едіңіз?',
    ru: 'Прочитайте сообщение. Как бы вы поступили?',
  ),
};

TrainingBadgeKind _badge(CyberKind k) => switch (k) {
  CyberKind.call => TrainingBadgeKind.call,
  CyberKind.sms => TrainingBadgeKind.sms,
  CyberKind.message => TrainingBadgeKind.message,
};

Lesson _lesson(CyberCase c) {
  final isCall = c.kind == CyberKind.call;
  return Lesson(
    id: c.lessonId,
    title: c.title,
    intro: c.intro,
    summary: LocalizedText(
      kk: 'Есте сақтаңыз: ${c.rule.kk}',
      ru: 'Правило на память: ${c.rule.ru}',
    ),
    indicator: LessonIndicator.scenario,
    extraVoice: [VoiceLine('${c.lessonId}.caller', c.fullText)],
    steps: [
      LessonStep(
        id: 'situation',
        scene: CyberSituationScene(c),
        // «Выбрать» in the panel; on calls «Завершить» is accepted too (#8).
        expected: const ExpectedAction(
          kPanelActionTarget,
          GestureKind.tap,
          alsoAccept: [ExpectedAction('hang_up', GestureKind.tap)],
        ),
        instruction: _situationInstruction(c.kind),
        hint: LocalizedText(
          kk:
              'Дайын болғанда «Таңдау» батырмасын басыңыз.'
              '${isCall ? ' Тұтқаны «Аяқтау» батырмасымен қоюға болады.' : ''}',
          ru:
              'Нажмите «Выбрать», когда будете готовы.'
              '${isCall ? ' Трубку можно положить кнопкой «Завершить».' : ''}',
        ),
        outcomeLabel: const LocalizedText(
          kk: 'Жағдайды тыңдау',
          ru: 'Разобрать ситуацию',
        ),
        badge: _badge(c.kind),
        panelAction: const LocalizedText(kk: 'Таңдау', ru: 'Выбрать'),
        autoAdvance: true,
      ),
      LessonStep(
        id: 'choice',
        scene: CyberChoiceScene(c),
        expected: const ExpectedAction('choices', GestureKind.choice),
        instruction: c.choiceInstruction,
        hint: const LocalizedText(
          kk: 'Кез келген нұсқаны таңдаңыз: жаза жоқ, әрі қарай талдау болады.',
          ru: 'Выберите любой вариант: наказания нет, дальше будет разбор.',
        ),
        outcomeLabel: const LocalizedText(
          kk: 'Әрекетті таңдау',
          ru: 'Выбрать действие',
        ),
        presentation: StepPresentation.panel,
        autoAdvance: true,
      ),
      LessonStep(
        id: 'breakdown',
        scene: CyberBreakdownScene(c),
        expected: const ExpectedAction(kNextTarget, GestureKind.next),
        instruction: const LocalizedText(
          kk: 'Талдау: айла қайда болды',
          ru: 'Разбор: где был подвох',
        ),
        hint: const LocalizedText(
          kk: 'Түсініп болған соң «Әрі қарай» батырмасын басыңыз.',
          ru: 'Прочитав, нажмите «Дальше».',
        ),
        outcomeLabel: const LocalizedText(
          kk: 'Айланы табу',
          ru: 'Найти подвох',
        ),
        presentation: StepPresentation.explainer,
      ),
    ],
  );
}

/// Module 4 «Кибербезопасность»: six scenarios (situation -> choice ->
/// breakdown), the memo and «Что делать, если уже отдали код».
final LearningModule cyberModule = LearningModule(
  id: 'cyber',
  title: const LocalizedText(kk: 'Киберқауіпсіздік', ru: 'Кибербезопасность'),
  shortTitle: const LocalizedText(kk: 'Қауіпсіздік', ru: 'Безопасность'),
  description: const LocalizedText(
    kk: 'Алаяқтарды тану: қоңыраулар, SMS және хабарламалар',
    ru: 'Как узнать мошенников: звонки, SMS и сообщения',
  ),
  icon: Icons.shield_outlined,
  lessons: [for (final c in cyberCases) _lesson(c)],
  extras: [
    ModuleExtra(
      id: 'cyber.memo',
      title: memoTitle,
      icon: Icons.checklist,
      builder: (_) => const CyberMemoScreen(),
    ),
    ModuleExtra(
      id: 'cyber.already_gave_code',
      title: alreadyGaveCodeTitle,
      icon: Icons.phone_in_talk_outlined,
      builder: (_) => const AlreadyGaveCodeScreen(),
    ),
  ],
);
