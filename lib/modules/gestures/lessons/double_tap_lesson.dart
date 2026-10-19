import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/double_tap_scene.dart';

const doubleTapLesson = Lesson(
  id: 'gestures.double_tap',
  title: LocalizedText(kk: 'Қос басу', ru: 'Двойное нажатие'),
  intro: LocalizedText(
    kk:
        'Қос басу — бір жерге қатар екі жылдам тию. Осылай фотоны үлкейтуге '
        'болады. Асықпаңыз: болмаса, қайта көріңіз.',
    ru:
        'Двойное нажатие — два быстрых касания подряд в одном месте. Так можно '
        'увеличить фото. Не спешите: если не получилось, попробуйте снова.',
  ),
  summary: LocalizedText(
    kk: 'Сіз фотоны қос басу арқылы үлкейтуді үйрендіңіз.',
    ru: 'Вы научились увеличивать фото двойным нажатием.',
  ),
  steps: [
    LessonStep(
      id: 'zoom_in',
      scene: DoubleTapPhotoScene(),
      expected: ExpectedAction('photo', GestureKind.doubleTap),
      instruction: LocalizedText(
        kk: 'Фотоны қатарынан екі рет басыңыз.',
        ru: 'Нажмите на фото два раза подряд.',
      ),
      hint: LocalizedText(
        kk: 'Фотоға тез, бір жерден екі рет тиіңіз.',
        ru: 'Коснитесь фото дважды, быстро и в одном месте.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Фотоны қос басумен үлкейту',
        ru: 'Увеличить фото двойным нажатием',
      ),
    ),
    LessonStep(
      id: 'zoom_out',
      scene: DoubleTapPhotoScene(startZoomed: true),
      expected: ExpectedAction('photo', GestureKind.doubleTap),
      instruction: LocalizedText(
        kk: 'Кішірейту үшін фотоны екі рет басыңыз.',
        ru: 'Нажмите на фото два раза, чтобы уменьшить.',
      ),
      hint: LocalizedText(
        kk: 'Дәл сол әдіс: фотоға тез екі рет тиіңіз.',
        ru: 'Так же, как раньше: быстро коснитесь фото дважды.',
      ),
      outcomeLabel: LocalizedText(kk: 'Фотоны кішірейту', ru: 'Уменьшить фото'),
    ),
    LessonStep(
      id: 'flowers',
      scene: DoubleTapPhotoScene(decoy: true),
      expected: ExpectedAction('photo', GestureKind.doubleTap),
      instruction: LocalizedText(
        kk: 'Гүлдер фотосын қос басумен үлкейтіңіз.',
        ru: 'Увеличьте фото цветов двойным нажатием.',
      ),
      hint: LocalizedText(
        kk: 'Гүлдер түскен фото керек. Оны екі рет басыңыз.',
        ru: 'Нужно фото с цветами. Нажмите на него два раза.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Дұрыс фотоны таңдау',
        ru: 'Выбрать нужное фото',
      ),
    ),
  ],
);
