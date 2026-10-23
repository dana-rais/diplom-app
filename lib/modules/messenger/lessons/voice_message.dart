import 'package:kadam/core/core.dart';

import '../scenes/voice_scenes.dart';

const voiceMessageLesson = Lesson(
  id: 'messenger.voice_message',
  title: LocalizedText(kk: 'Дыбыстық хабарлама', ru: 'Голосовое сообщение'),
  intro: LocalizedText(
    kk:
        'Жазудың орнына дауыспен хабарлама жібереміз. '
        'Микрофон жалған: ештеңе жазылмайды.',
    ru:
        'Вместо текста отправим голосовое сообщение. '
        'Микрофон учебный: ничего не записывается.',
  ),
  summary: LocalizedText(
    kk: 'Енді дыбыстық хабарлама жазып, жібере және тыңдай аласыз.',
    ru: 'Теперь вы можете записать, отправить и прослушать голосовое.',
  ),
  steps: [
    LessonStep(
      id: 'record',
      scene: VoiceRecordScene(),
      expected: ExpectedAction('mic', GestureKind.holdToRecord),
      hintKind: GestureKind.holdToRecord,
      instruction: LocalizedText(
        kk: 'Микрофонды басып ұстап тұрыңыз, сосын босатыңыз.',
        ru: 'Нажмите и держите микрофон, потом отпустите.',
      ),
      hint: LocalizedText(
        kk:
            'Түймені ұзағырақ ұстаңыз, «Жіберу үшін босатыңыз» '
            'жазуы шыққанша.',
        ru:
            'Держите кнопку дольше, пока не появится '
            'надпись «Отпустите — отправится».',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Дауыспен жазып жіберу',
        ru: 'Записать голосовое',
      ),
    ),
    LessonStep(
      id: 'play',
      scene: VoicePlayScene(),
      expected: ExpectedAction('play', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Тыңдау үшін үшбұрышты түймені басыңыз.',
        ru: 'Нажмите кнопку-треугольник, чтобы послушать.',
      ),
      hint: LocalizedText(
        kk: 'Хабарламаның сол жағындағы дөңгелек түймені басыңыз.',
        ru: 'Нажмите круглую кнопку слева в сообщении.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Хабарламаны тыңдау',
        ru: 'Прослушать сообщение',
      ),
    ),
    LessonStep(
      id: 'cancel',
      scene: VoiceRecordScene(cancelPractice: true),
      expected: ExpectedAction('mic', GestureKind.swipeLeft),
      hintKind: GestureKind.swipeLeft,
      instruction: LocalizedText(
        kk: 'Микрофонды ұстап, солға сырғытыңыз — жазба болдырылмайды.',
        ru: 'Держите микрофон и смахните влево — запись отменится.',
      ),
      hint: LocalizedText(
        kk: 'Түймеден саусақты алмай, ақырын солға жылжытыңыз.',
        ru: 'Не отпуская кнопку, медленно сдвиньте палец влево.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Жазбаны болдырмау',
        ru: 'Отменить запись',
      ),
    ),
  ],
);
