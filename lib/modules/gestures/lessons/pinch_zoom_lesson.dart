import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/pinch_scene.dart';

const pinchZoomLesson = Lesson(
  id: 'gestures.pinch_zoom',
  title: LocalizedText(kk: 'Шымшып үлкейту', ru: 'Зум щипком'),
  intro: LocalizedText(
    kk:
        'Шымшу — экранда екі саусақ. Үлкейту үшін оларды алшақ жылжытыңыз, '
        'кішірейту үшін жақындатыңыз. Осылай ұсақ мәтінді оқу оңай.',
    ru:
        'Щипок — два пальца на экране. Разводите их в стороны, чтобы '
        'увеличить, и сводите вместе, чтобы уменьшить. Так удобно читать '
        'мелкий текст.',
  ),
  summary: LocalizedText(
    kk: 'Сіз ұсақ мәтінді екі саусақпен үлкейтуді үйрендіңіз.',
    ru: 'Вы научились увеличивать мелкий текст двумя пальцами.',
  ),
  steps: [
    LessonStep(
      id: 'zoom_in',
      scene: PinchDocScene(),
      expected: ExpectedAction('receipt', GestureKind.pinchZoom, value: 'in'),
      instruction: LocalizedText(
        kk: 'Үлкейту үшін түбіртекте екі саусағыңызды алшақтатыңыз.',
        ru: 'Разведите два пальца на квитанции, чтобы увеличить.',
      ),
      hint: LocalizedText(
        kk: 'Екі саусақпен қатар тиіп, оларды бүйірге алшақтатыңыз.',
        ru: 'Коснитесь двумя пальцами рядом и разводите их в стороны.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Түбіртекті шымшып үлкейту',
        ru: 'Увеличить квитанцию щипком',
      ),
    ),
    LessonStep(
      id: 'zoom_out',
      scene: PinchDocScene(startZoomed: true),
      expected: ExpectedAction('receipt', GestureKind.pinchZoom, value: 'out'),
      instruction: LocalizedText(
        kk: 'Кішірейту үшін екі саусағыңызды жақындатыңыз.',
        ru: 'Сведите два пальца вместе, чтобы уменьшить.',
      ),
      hint: LocalizedText(
        kk: 'Екі саусақпен алшақ тиіп, оларды бір-біріне жақындатыңыз.',
        ru: 'Коснитесь двумя пальцами в стороне и сводите их вместе.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Кері кішірейту',
        ru: 'Уменьшить обратно',
      ),
    ),
    LessonStep(
      id: 'recipe',
      scene: PinchDocScene(document: PinchDocument.recipe),
      expected: ExpectedAction('receipt', GestureKind.pinchZoom, value: 'in'),
      instruction: LocalizedText(
        kk: 'Саусақтарыңызды алшақтатып, рецептті оқыңыз.',
        ru: 'Разведите пальцы и прочитайте рецепт.',
      ),
      hint: LocalizedText(
        kk: 'Екі саусақпен қатар тиіп, оларды бүйірге алшақтатыңыз.',
        ru: 'Коснитесь двумя пальцами рядом и разводите их в стороны.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Рецепттің ұсақ мәтінін үлкейту',
        ru: 'Увеличить мелкий текст рецепта',
      ),
    ),
  ],
);
