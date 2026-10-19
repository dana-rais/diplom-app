import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/swipe_scenes.dart';

const swipeLesson = Lesson(
  id: 'gestures.swipe',
  title: LocalizedText(kk: 'Сырғыту', ru: 'Свайп'),
  intro: LocalizedText(
    kk:
        'Сырғыту — саусақты экранда жылдам жылжыту. Осылай фотоларды '
        'парақтайды, хабарландыруларды алып тастайды. Саусақты бүйірге '
        'жүргізіп, көтеріңіз.',
    ru:
        'Свайп — быстрое движение пальцем по экрану. Так листают фотографии '
        'и убирают уведомления. Ведите палец в сторону и отпустите.',
  ),
  summary: LocalizedText(
    kk: 'Сіз фотоларды парақтап, хабарландыруларды сырғытып тастауды үйрендіңіз.',
    ru: 'Вы научились листать фото и смахивать уведомления.',
  ),
  steps: [
    LessonStep(
      id: 'left',
      scene: SwipePagerScene(),
      expected: ExpectedAction('pager', GestureKind.swipeLeft),
      instruction: LocalizedText(
        kk: 'Саусағыңызды солға жүргізіңіз: келесі фото.',
        ru: 'Проведите пальцем влево: следующее фото.',
      ),
      hint: LocalizedText(
        kk: 'Фотоға тиіп, саусағыңызды солға жүргізіңіз де, көтеріңіз.',
        ru: 'Коснитесь фото, ведите палец влево и отпустите.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Фотоны солға парақтау',
        ru: 'Перелистнуть фото влево',
      ),
    ),
    LessonStep(
      id: 'right',
      scene: SwipePagerScene(startPage: 1),
      expected: ExpectedAction('pager', GestureKind.swipeRight),
      instruction: LocalizedText(
        kk: 'Саусағыңызды оңға жүргізіңіз: алдыңғы фото.',
        ru: 'Проведите пальцем вправо: прошлое фото.',
      ),
      hint: LocalizedText(
        kk: 'Фотоға тиіп, саусағыңызды оңға жүргізіңіз де, көтеріңіз.',
        ru: 'Коснитесь фото, ведите палец вправо и отпустите.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Фотоны оңға қайтару',
        ru: 'Вернуть фото вправо',
      ),
    ),
    LessonStep(
      id: 'dismiss',
      scene: SwipeDismissScene(),
      expected: ExpectedAction(
        'notification',
        GestureKind.swipeLeft,
        alsoAccept: [ExpectedAction('notification', GestureKind.swipeRight)],
      ),
      instruction: LocalizedText(
        kk: 'Хабарландыруды бүйірге сырғытып тастаңыз.',
        ru: 'Смахните уведомление в сторону.',
      ),
      hint: LocalizedText(
        kk: 'Хабарландыруға тиіп, саусағыңызды бүйірге жүргізіңіз.',
        ru: 'Коснитесь уведомления и ведите палец вбок.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Хабарландыруды сырғытып тастау',
        ru: 'Смахнуть уведомление',
      ),
    ),
  ],
);
