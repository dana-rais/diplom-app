import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/long_press_scene.dart';

const longPressLesson = Lesson(
  id: 'gestures.long_press',
  title: LocalizedText(kk: 'Ұзақ басу', ru: 'Долгое нажатие'),
  intro: LocalizedText(
    kk:
        'Ұзақ басу — тиіп, саусағыңызды ұстап тұрыңыз. Шеңбер толып барады. '
        'Толғанда саусағыңызды көтеріңіз.',
    ru:
        'Долгое нажатие — коснитесь и подержите палец. Круг будет '
        'заполняться. Когда он заполнится, уберите палец.',
  ),
  summary: LocalizedText(
    kk: 'Сіз шеңбер толғанша саусақты ұстап тұруды үйрендіңіз.',
    ru: 'Вы научились удерживать палец, пока круг не заполнится.',
  ),
  steps: [
    LessonStep(
      id: 'hold',
      scene: LongPressFillScene(),
      expected: ExpectedAction('circle', GestureKind.longPress),
      instruction: LocalizedText(
        kk: 'Шеңбер толғанша саусағыңызды ұстап тұрыңыз.',
        ru: 'Держите палец на круге, пока он не заполнится.',
      ),
      hint: LocalizedText(
        kk: 'Саусағыңызды бірден көтермеңіз. Шеңбер толғанша күтіңіз.',
        ru: 'Не убирайте палец сразу. Подождите, пока круг заполнится.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Шеңберде саусақты ұстап тұру',
        ru: 'Удержать палец на круге',
      ),
    ),
    LessonStep(
      id: 'filled',
      scene: LongPressFillScene(decoy: true),
      expected: ExpectedAction('circle', GestureKind.longPress),
      instruction: LocalizedText(
        kk: 'Боялған шеңберде саусағыңызды ұстап тұрыңыз.',
        ru: 'Удержите палец на закрашенном круге.',
      ),
      hint: LocalizedText(
        kk: 'Боялған шеңбер керек. Саусағыңызды соның үстінде ұстаңыз.',
        ru: 'Нужен закрашенный круг. Держите палец на нём.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Дұрыс шеңберді ұстап тұру',
        ru: 'Удержать нужный круг',
      ),
    ),
    LessonStep(
      id: 'small',
      scene: LongPressFillScene(diameter: 72),
      expected: ExpectedAction('circle', GestureKind.longPress),
      instruction: LocalizedText(
        kk: 'Кішкентай шеңберде саусағыңызды ұстап тұрыңыз.',
        ru: 'Удержите палец на маленьком круге.',
      ),
      hint: LocalizedText(
        kk: 'Шеңбер толғанша саусағыңызды көтермеңіз.',
        ru: 'Не убирайте палец, пока круг не заполнится.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Кішкентай шеңберді ұстап тұру',
        ru: 'Удержать маленький круг',
      ),
    ),
  ],
);
