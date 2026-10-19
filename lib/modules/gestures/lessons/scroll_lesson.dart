import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/scroll_scene.dart';

const scrollLesson = Lesson(
  id: 'gestures.scroll',
  title: LocalizedText(kk: 'Тізімді айналдыру', ru: 'Прокрутка'),
  intro: LocalizedText(
    kk:
        'Экранға бәрі сыймаса, тізімді айналдырады. Саусағыңызды жоғары '
        'жүргізсеңіз, төменгі тармақтар көрінеді.',
    ru:
        'Прокрутка нужна, когда на экране помещается не всё. Ведите палец '
        'вверх, и внизу появятся новые пункты списка.',
  ),
  summary: LocalizedText(
    kk: 'Сіз тізімді айналдырып, қажетті тармақты табуды үйрендіңіз.',
    ru: 'Вы научились прокручивать список и находить нужный пункт.',
  ),
  steps: [
    LessonStep(
      id: 'down',
      scene: ScrollListScene(),
      expected: ExpectedAction('list', GestureKind.scroll, value: 'down'),
      instruction: LocalizedText(
        kk: 'Тізімді төмен айналдыру үшін саусағыңызды жоғары жүргізіңіз.',
        ru: 'Проведите пальцем вверх, чтобы пролистать список вниз.',
      ),
      hint: LocalizedText(
        kk: 'Саусағыңызды тізімге қойып, жоғары жүргізіңіз.',
        ru: 'Положите палец на список и ведите его вверх.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Тізімді төмен айналдыру',
        ru: 'Пролистать список вниз',
      ),
    ),
    LessonStep(
      id: 'find',
      scene: ScrollListScene(reportScroll: false),
      expected: ExpectedAction('item_pear', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Тізімнен «Алмұртты» тауып, басыңыз.',
        ru: 'Найдите в списке «Груши» и нажмите.',
      ),
      hint: LocalizedText(
        kk: '«Алмұрт» көрінгенше тізімді саусақпен жоғары жүргізіңіз.',
        ru: 'Листайте список пальцем вверх, пока не увидите «Груши».',
      ),
      outcomeLabel: LocalizedText(
        kk: '«Алмұрт» тармағын табу',
        ru: 'Найти пункт «Груши»',
      ),
      hintTargetId: 'list',
      hintKind: GestureKind.swipeUp,
    ),
    LessonStep(
      id: 'up',
      scene: ScrollListScene(startScrolled: true),
      expected: ExpectedAction('list', GestureKind.scroll, value: 'up'),
      instruction: LocalizedText(
        kk: 'Жоғарыға оралу үшін саусағыңызды төмен жүргізіңіз.',
        ru: 'Проведите пальцем вниз, чтобы вернуться наверх.',
      ),
      hint: LocalizedText(
        kk: 'Саусағыңызды тізімге қойып, төмен жүргізіңіз.',
        ru: 'Положите палец на список и ведите его вниз.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Тізімнің басына оралу',
        ru: 'Вернуться к началу списка',
      ),
    ),
  ],
);
