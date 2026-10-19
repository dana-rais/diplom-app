import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/drag_scene.dart';

const dragLesson = Lesson(
  id: 'gestures.drag',
  title: LocalizedText(kk: 'Сүйреу', ru: 'Перетаскивание'),
  intro: LocalizedText(
    kk:
        'Сүйреу — затқа тиіп, көтермей қажетті жерге дейін жүргізіп, сосын '
        'көтеріңіз. Осылай файлдар мен фотоларды жылжытады.',
    ru:
        'Перетаскивание — коснитесь предмета, не отпуская, проведите палец до '
        'нужного места и отпустите. Так можно переносить файлы и фото.',
  ),
  summary: LocalizedText(
    kk: 'Сіз заттарды саусақпен жылжытуды үйрендіңіз.',
    ru: 'Вы научились переносить предметы пальцем.',
  ),
  steps: [
    LessonStep(
      id: 'photo',
      scene: DragToBinScene(),
      expected: ExpectedAction(
        'item',
        GestureKind.drag,
        value: 'bin',
        dropTargetId: 'bin',
      ),
      instruction: LocalizedText(
        kk: 'Фотоны себетке сүйреңіз.',
        ru: 'Перетащите фото в корзину.',
      ),
      hint: LocalizedText(
        kk: 'Фотоға тиіп, көтермей, себетке қарай жүргізіңіз.',
        ru: 'Коснитесь фото и, не отпуская, ведите к корзине.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Фотоны себетке жылжыту',
        ru: 'Перенести фото в корзину',
      ),
    ),
    LessonStep(
      id: 'letter',
      scene: DragToBinScene(item: DragItem.letter, decoy: true),
      expected: ExpectedAction(
        'item',
        GestureKind.drag,
        value: 'bin',
        dropTargetId: 'bin',
      ),
      instruction: LocalizedText(
        kk: 'Хатты қалтаға емес, себетке сүйреңіз.',
        ru: 'Перетащите письмо в корзину, не в папку.',
      ),
      hint: LocalizedText(
        kk: 'Қалта емес, себет керек. Саусағыңызды себет үстінде көтеріңіз.',
        ru: 'Нужна корзина, а не папка. Отпустите палец над корзиной.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Қалтаны емес, себетті таңдау',
        ru: 'Выбрать корзину, а не папку',
      ),
    ),
    LessonStep(
      id: 'file',
      scene: DragToBinScene(item: DragItem.file, binFirst: true),
      expected: ExpectedAction(
        'item',
        GestureKind.drag,
        value: 'bin',
        dropTargetId: 'bin',
      ),
      instruction: LocalizedText(
        kk: 'Ескі файлды себетке сүйреңіз.',
        ru: 'Перетащите старый файл в корзину.',
      ),
      hint: LocalizedText(
        kk: 'Файлға тиіп, көтермей, солға қарай себетке жүргізіңіз.',
        ru: 'Коснитесь файла и, не отпуская, ведите влево к корзине.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Файлды себетке жылжыту',
        ru: 'Перенести файл в корзину',
      ),
    ),
  ],
);
