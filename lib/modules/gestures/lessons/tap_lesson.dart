import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/tap_scene.dart';

const tapLesson = Lesson(
  id: 'gestures.tap',
  title: LocalizedText(kk: 'Бір рет басу', ru: 'Одно нажатие'),
  intro: LocalizedText(
    kk:
        'Басу — ең қарапайым әрекет. Саусағыңызбен экранға бір рет тиіп, '
        'бірден көтеріңіз. Мұнда қателесуге болады: ақша мен деректер жасанды.',
    ru:
        'Нажатие — самое простое действие. Коснитесь экрана пальцем один раз '
        'и сразу уберите палец. Здесь можно ошибаться: деньги и данные '
        'ненастоящие.',
  ),
  summary: LocalizedText(
    kk: 'Сіз әртүрлі өлшемдегі түймелерді басуды үйрендіңіз.',
    ru: 'Вы научились нажимать на кнопки разного размера.',
  ),
  steps: [
    LessonStep(
      id: 'big',
      scene: TapCirclesScene(targetSize: 120),
      expected: ExpectedAction('circle', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Үлкен шеңберді басыңыз.',
        ru: 'Нажмите на большой круг.',
      ),
      hint: LocalizedText(
        kk: 'Саусақ қайда басу керектігін көрсетеді. Қайталап көріңіз.',
        ru: 'Палец показывает, куда нажать. Попробуйте ещё раз.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Үлкен шеңберді басу',
        ru: 'Нажать на большой круг',
      ),
    ),
    LessonStep(
      id: 'medium',
      scene: TapCirclesScene(
        targetSize: 88,
        decoys: 2,
        decoySize: 64,
        targetIndex: 1,
      ),
      expected: ExpectedAction('circle', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Боялған шеңберді басыңыз.',
        ru: 'Нажмите на закрашенный круг.',
      ),
      hint: LocalizedText(
        kk: 'Қажетті шеңбердің іші боялған. Дәл соны басыңыз.',
        ru: 'Нужный круг закрашен. Нажмите именно на него.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Орташа шеңберді басу',
        ru: 'Нажать на средний круг',
      ),
    ),
    LessonStep(
      id: 'small',
      scene: TapCirclesScene(
        targetSize: 56,
        decoys: 2,
        decoySize: 80,
        targetIndex: 2,
      ),
      expected: ExpectedAction('circle', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Кішкентай боялған шеңберді басыңыз.',
        ru: 'Нажмите на маленький закрашенный круг.',
      ),
      hint: LocalizedText(
        kk: 'Ең кішкентай шеңбер боялған. Оны мұқият басыңыз.',
        ru: 'Самый маленький круг закрашен. Нажмите на него точнее.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Кішкентай шеңберді басу',
        ru: 'Нажать на маленький круг',
      ),
    ),
  ],
);
