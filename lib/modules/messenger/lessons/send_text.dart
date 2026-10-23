import 'package:kadam/core/core.dart';

import '../scenes/chat_list_scene.dart';
import '../scenes/chat_scene.dart';

const sendTextLesson = Lesson(
  id: 'messenger.send_text',
  title: LocalizedText(kk: 'Хабарлама жазу', ru: 'Написать сообщение'),
  intro: LocalizedText(
    kk:
        'Немереңізге «Хабар» мессенджерінде хабарлама жібереміз. '
        'Бұл оқу мессенджері: хабарлама ешкімге жетпейді.',
    ru:
        'Напишем внуку в мессенджере «Хабар». '
        'Это учебный мессенджер: сообщение никому не уйдёт.',
  ),
  summary: LocalizedText(
    kk: 'Енді чатты ашып, хабарлама жазып, жібере аласыз.',
    ru: 'Теперь вы можете открыть чат, написать сообщение и отправить его.',
  ),
  steps: [
    LessonStep(
      id: 'open_chat',
      scene: ChatListScene(),
      expected: ExpectedAction('chat_arman', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Арман, немерем» чатын басыңыз.',
        ru: 'Нажмите на чат «Арман, внук».',
      ),
      hint: LocalizedText(
        kk: 'Тізімдегі «Арман, немерем» жолын басыңыз.',
        ru: 'Нужна строка «Арман, внук». Нажмите прямо на неё.',
      ),
      outcomeLabel: LocalizedText(kk: 'Чатты ашу', ru: 'Открыть чат'),
    ),
    LessonStep(
      id: 'tap_input',
      scene: ChatScene(ChatStage.empty),
      expected: ExpectedAction('input', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Хабарлама жазатын жолды басыңыз.',
        ru: 'Нажмите на строку, где пишут сообщение.',
      ),
      hint: LocalizedText(
        kk: 'Төмендегі жол — мәтін осында жазылады. Оны басыңыз.',
        ru: 'Строка внизу — здесь пишут текст. Нажмите на неё.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Жазатын жолды ашу',
        ru: 'Открыть строку ввода',
      ),
    ),
    LessonStep(
      id: 'pick_text',
      scene: ChatScene(ChatStage.keyboard),
      expected: ExpectedAction(
        'suggestions',
        GestureKind.enterText,
        value: 'how_are_you',
      ),
      instruction: LocalizedText(
        kk: 'Пернетақта үстінен «Қалыңыз қалай?» таңдаңыз.',
        ru: 'Выберите подсказку «Как дела?» над клавиатурой.',
      ),
      hint: LocalizedText(
        kk:
            '«Қалыңыз қалай?» дегенді басыңыз, «Сәлем» емес. '
            'Әріп теру керек емес.',
        ru:
            'Нажмите «Как дела?», а не «Привет». '
            'Печатать буквы не нужно.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Дайын мәтінді таңдау',
        ru: 'Выбрать готовый текст',
      ),
    ),
    LessonStep(
      id: 'send',
      scene: ChatScene(ChatStage.typed),
      expected: ExpectedAction('send', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Мәтін дайын. Жебелі «Жіберу» түймесін басыңыз.',
        ru: 'Текст готов. Нажмите кнопку со стрелкой — «Отправить».',
      ),
      hint: LocalizedText(
        kk: 'Оң жақтағы жебелі түйме хабарламаны жібереді.',
        ru: 'Кнопка со стрелкой справа отправляет сообщение.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Хабарламаны жіберу',
        ru: 'Отправить сообщение',
      ),
    ),
    LessonStep(
      id: 'read_ticks',
      scene: ChatScene(ChatStage.sent),
      expected: ExpectedAction('ticks', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Белгілер «жеткізілді» дегенді білдіреді. Белгілерді басыңыз.',
        ru: 'Галочки значат «доставлено». Нажмите на галочки.',
      ),
      hint: LocalizedText(
        kk: 'Хабарлама астындағы екі белгіні басыңыз.',
        ru: 'Нажмите на две галочки под сообщением.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Жеткізілгенін тексеру',
        ru: 'Проверить, что доставлено',
      ),
    ),
  ],
);
