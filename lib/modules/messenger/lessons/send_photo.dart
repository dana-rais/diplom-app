import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../scenes/attach_scenes.dart';
import '../scenes/chat_scene.dart';

const _ask = LocalizedText(kk: 'Сурет жібер!', ru: 'Пришли фото!');

const sendPhotoLesson = Lesson(
  id: 'messenger.send_photo',
  title: LocalizedText(kk: 'Сурет жіберу', ru: 'Отправить фото'),
  intro: LocalizedText(
    kk:
        'Қызыңызға гүлдердің суретін жібереміз. '
        'Галерея оқу үшін жасалған, суреттер жалған.',
    ru:
        'Отправим дочери фото цветов. '
        'Галерея учебная, картинки ненастоящие.',
  ),
  summary: LocalizedText(
    kk: 'Енді галереядан суретті таңдап, чатқа жібере аласыз.',
    ru: 'Теперь вы можете выбрать фото в галерее и отправить его в чат.',
  ),
  steps: [
    LessonStep(
      id: 'attach',
      scene: ChatScene(ChatStage.attach, partner: kNameAigerim, incoming: _ask),
      expected: ExpectedAction('attach', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Қысқышты басыңыз — сурет осылай қосылады.',
        ru: 'Нажмите на скрепку — так добавляют фото.',
      ),
      hint: LocalizedText(
        kk: 'Қысқыш — жолдың сол жағындағы дөңгелек түйме.',
        ru: 'Скрепка — круглая кнопка слева от строки ввода.',
      ),
      outcomeLabel: LocalizedText(kk: 'Қысқышты басу', ru: 'Нажать скрепку'),
    ),
    LessonStep(
      id: 'pick_gallery',
      scene: AttachMenuScene(),
      expected: ExpectedAction('pick_gallery', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Галереядан сурет» таңдаңыз.',
        ru: 'Выберите «Фото из галереи».',
      ),
      hint: LocalizedText(
        kk: 'Бірінші жол — «Галереядан сурет». Оны басыңыз.',
        ru: 'Первая строка — «Фото из галереи». Нажмите на неё.',
      ),
      outcomeLabel: LocalizedText(kk: 'Галереяны ашу', ru: 'Открыть галерею'),
    ),
    LessonStep(
      id: 'pick_flowers',
      scene: GalleryScene(),
      expected: ExpectedAction('photo_flowers', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Гүлдер» суретін тауып, басыңыз.',
        ru: 'Найдите картинку «Цветы» и нажмите на неё.',
      ),
      hint: LocalizedText(
        kk: 'Қажет сурет — «Гүлдер» деп жазылған.',
        ru: 'Нужна картинка, под которой написано «Цветы».',
      ),
      outcomeLabel: LocalizedText(kk: 'Суретті таңдау', ru: 'Выбрать фото'),
    ),
    LessonStep(
      id: 'send_photo',
      scene: PhotoPreviewScene(),
      expected: ExpectedAction('send_photo', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Үлкен «Жіберу» түймесін басыңыз.',
        ru: 'Нажмите большую кнопку «Отправить».',
      ),
      hint: LocalizedText(
        kk: 'Көк үлкен түйме суретті чатқа жібереді.',
        ru: 'Большая синяя кнопка отправляет фото в чат.',
      ),
      outcomeLabel: LocalizedText(kk: 'Суретті жіберу', ru: 'Отправить фото'),
    ),
  ],
);
