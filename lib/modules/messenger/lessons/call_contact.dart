import 'package:kadam/core/core.dart';

import '../scenes/call_scene.dart';
import '../scenes/contact_card_scene.dart';
import '../scenes/contacts_scene.dart';

const callContactLesson = Lesson(
  id: 'messenger.call_contact',
  title: LocalizedText(kk: 'Жақынға қоңырау шалу', ru: 'Позвонить близкому'),
  intro: LocalizedText(
    kk:
        'Контактілер тізімінен қоңырау шалуды үйренеміз. '
        'Бұл оқу телефоны: нақты қоңырау шалынбайды.',
    ru:
        'Научимся звонить из списка контактов. '
        'Это учебный телефон: настоящий звонок не совершается.',
  ),
  summary: LocalizedText(
    kk: 'Енді тізімнен қажетті адамды тауып, оған қоңырау шала аласыз.',
    ru: 'Теперь вы можете найти нужного человека в списке и позвонить ему.',
  ),
  steps: [
    LessonStep(
      id: 'pick_contact',
      scene: ContactsScene(),
      expected: ExpectedAction('contact_aigerim', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Тізімнен «Айгерим, қызым» атын тауып, басыңыз.',
        ru: 'Найдите в списке «Айгерим, дочь» и нажмите на имя.',
      ),
      hint: LocalizedText(
        kk: 'Дерлік болды. «Айгерим, қызым» жолын тауып, тікелей басыңыз.',
        ru: 'Почти. Нужна строка «Айгерим, дочь». Нажмите прямо на неё.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Контактіні таңдау',
        ru: 'Выбрать контакт',
      ),
    ),
    LessonStep(
      id: 'press_call',
      scene: ContactCardScene(),
      expected: ExpectedAction('call', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Үлкен жасыл «Қоңырау шалу» түймесін басыңыз.',
        ru: 'Нажмите большую зелёную кнопку «Позвонить».',
      ),
      hint: LocalizedText(
        kk:
            'Жасыл түйме — «Қоңырау шалу». «Жазу» түймесі '
            'хабарлама жібереді, қоңырау шалмайды.',
        ru:
            'Зелёная кнопка — «Позвонить». Кнопка «Написать» '
            'отправляет сообщение, а не звонит.',
      ),
      outcomeLabel: LocalizedText(
        kk: '«Қоңырау шалу» түймесін басу',
        ru: 'Нажать «Позвонить»',
      ),
    ),
    LessonStep(
      id: 'end_call',
      scene: CallScene(CallStage.active),
      expected: ExpectedAction('end_call', GestureKind.tap),
      badge: TrainingBadgeKind.call,
      instruction: LocalizedText(
        kk: 'Сөйлестіңіз бе? Қызыл «Аяқтау» түймесін басыңыз.',
        ru: 'Поговорили? Нажмите красную кнопку «Завершить».',
      ),
      hint: LocalizedText(
        kk: 'Төмендегі қызыл түйме — «Аяқтау». Ол қоңырауды аяқтайды.',
        ru: 'Красная кнопка внизу — «Завершить». Она заканчивает звонок.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Қоңырауды аяқтау',
        ru: 'Завершить звонок',
      ),
    ),
  ],
);
