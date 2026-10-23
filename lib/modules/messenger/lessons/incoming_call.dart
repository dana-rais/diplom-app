import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../scenes/call_scene.dart';

const incomingCallLesson = Lesson(
  id: 'messenger.incoming_call',
  title: LocalizedText(
    kk: 'Кіріс қоңырауға жауап беру',
    ru: 'Ответить на звонок',
  ),
  intro: LocalizedText(
    kk:
        'Сізге қоңырау шалады. Қоңырауға түймемен де, '
        'саусақты жоғары сырғытып та жауап беруге болады.',
    ru:
        'Вам звонят. Ответить можно кнопкой или смахиванием пальца вверх. '
        'Это учебный звонок.',
  ),
  summary: LocalizedText(
    kk: 'Енді кіріс қоңырауға жауап беріп, оны аяқтай аласыз.',
    ru: 'Теперь вы можете ответить на звонок и завершить разговор.',
  ),
  steps: [
    LessonStep(
      id: 'accept',
      scene: CallScene(CallStage.incoming, name: kNameArman),
      expected: ExpectedAction(
        'accept',
        GestureKind.tap,
        alsoAccept: [ExpectedAction('accept', GestureKind.swipeUp)],
      ),
      badge: TrainingBadgeKind.call,
      hintTargetId: 'accept',
      hintKind: GestureKind.swipeUp,
      instruction: LocalizedText(
        kk: '«Қабылдау» түймесін басыңыз немесе жасыл түймені жоғары сырғытыңыз.',
        ru: 'Нажмите «Принять» или смахните зелёную кнопку вверх.',
      ),
      hint: LocalizedText(
        kk:
            'Жасыл «Қабылдау» түймесі. Оны басыңыз '
            'немесе саусағыңызды жоғары жүргізіңіз.',
        ru:
            'Зелёная кнопка «Принять». Нажмите на неё '
            'или проведите пальцем вверх.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Қоңырауға жауап беру',
        ru: 'Ответить на звонок',
      ),
    ),
    LessonStep(
      id: 'speaker',
      scene: CallScene(CallStage.active, name: kNameArman),
      expected: ExpectedAction('speaker', GestureKind.tap),
      badge: TrainingBadgeKind.call,
      instruction: LocalizedText(
        kk: 'Дауыс зорайтқышты қосыңыз: «Динамик» түймесін басыңыз.',
        ru: 'Включите громкую связь: нажмите «Динамик».',
      ),
      hint: LocalizedText(
        kk: '«Динамик» түймесі қызыл түйменің үстінде. Оны бір рет басыңыз.',
        ru: 'Кнопка «Динамик» над красной кнопкой. Нажмите её один раз.',
      ),
      outcomeLabel: LocalizedText(kk: 'Динамикті қосу', ru: 'Включить динамик'),
    ),
    LessonStep(
      id: 'end_call',
      scene: CallScene(CallStage.active, name: kNameArman),
      expected: ExpectedAction('end_call', GestureKind.tap),
      badge: TrainingBadgeKind.call,
      instruction: LocalizedText(
        kk: 'Әңгіме аяқталды. Қызыл «Аяқтау» түймесін басыңыз.',
        ru: 'Разговор окончен. Нажмите красную кнопку «Завершить».',
      ),
      hint: LocalizedText(
        kk: 'Төмендегі қызыл түйме әңгімені аяқтайды.',
        ru: 'Красная кнопка внизу заканчивает разговор.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Қоңырауды аяқтау',
        ru: 'Завершить звонок',
      ),
    ),
  ],
);
