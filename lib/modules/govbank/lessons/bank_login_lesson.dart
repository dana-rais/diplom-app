import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/gb_scenes.dart';
import '../scenes/login_scenes.dart';
import '../widgets/gb_widgets.dart';

const _phone = LocalizedText(
  kk: '+7 (000) 000-00-00',
  ru: '+7 (000) 000-00-00',
);

const bankLoginLesson = Lesson(
  id: 'govbank.bank_login',
  title: LocalizedText(kk: 'Банкке кіру', ru: 'Вход в банк'),
  intro: LocalizedText(
    kk: '«Демо Банкке» кірейік: телефон нөмірі, SMS-тегі код және ПИН-код. Бәрі оқу үшін.',
    ru: 'Войдём в «Демо Банк»: номер телефона, код из SMS и ПИН-код. Всё понарошку.',
  ),
  summary: LocalizedText(
    kk: 'Сіз банкке кірдіңіз: телефон, SMS-код және өз ПИН-ңіз. SMS-кодты да, ПИН-ді де ешкімге айтпаңыз.',
    ru: 'Вы вошли в банк: телефон, код из SMS и свой ПИН. Ни код из SMS, ни ПИН никому не говорите.',
  ),
  steps: [
    LessonStep(
      id: 'phone',
      scene: FieldScene(
        brand: GbBrand.bank,
        title: LocalizedText(kk: 'Кіру', ru: 'Вход'),
        fieldLabel: LocalizedText(kk: 'Телефон нөмірі', ru: 'Номер телефона'),
        placeholder: LocalizedText(
          kk: 'Төмендегі нөмірге басыңыз',
          ru: 'Нажмите на номер ниже',
        ),
        value: _phone,
        chipId: 'phone_chip',
      ),
      expected: ExpectedAction('phone_chip', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Телефон нөміріне басыңыз',
        ru: 'Нажмите на номер телефона',
      ),
      hint: LocalizedText(
        kk: 'Өрістің астындағы нөмір жолына басыңыз.',
        ru: 'Нажмите на строку с номером под полем.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Телефон нөмірін таңдау',
        ru: 'Выбрать номер телефона',
      ),
    ),
    LessonStep(
      id: 'get_code',
      scene: FieldScene(
        brand: GbBrand.bank,
        title: LocalizedText(kk: 'Кіру', ru: 'Вход'),
        fieldLabel: LocalizedText(kk: 'Телефон нөмірі', ru: 'Номер телефона'),
        placeholder: _phone,
        value: _phone,
        buttonId: 'get_code',
        buttonLabel: LocalizedText(kk: 'Кодты алу', ru: 'Получить код'),
      ),
      expected: ExpectedAction('get_code', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Кодты алу» түймесін басыңыз',
        ru: 'Нажмите «Получить код»',
      ),
      hint: LocalizedText(
        kk: 'Төменгі үлкен түймені басыңыз: «Кодты алу».',
        ru: 'Большая кнопка внизу: «Получить код».',
      ),
      outcomeLabel: LocalizedText(kk: 'Кодты сұрау', ru: 'Запросить код'),
    ),
    LessonStep(
      id: 'sms',
      scene: SmsShadeScene(),
      expected: ExpectedAction('sms', GestureKind.tap),
      badge: TrainingBadgeKind.sms,
      instruction: LocalizedText(
        kk: '«Демо Банктің» SMS-іне басыңыз',
        ru: 'Нажмите на SMS от «Демо Банка»',
      ),
      hint: LocalizedText(
        kk: 'Хабарландырулар тақтасындағы «Демо Банк» хабарын ашыңыз.',
        ru: 'Откройте сообщение «Демо Банк» в шторке уведомлений.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Кодпен SMS-ті ашу',
        ru: 'Открыть SMS с кодом',
      ),
    ),
    LessonStep(
      id: 'code',
      scene: EntryScene(GbEntryKind.smsCode),
      expected: ExpectedAction(
        'code_pad',
        GestureKind.enterText,
        value: kGbSmsCode,
      ),
      instruction: LocalizedText(
        kk: 'SMS-тегі $kGbSmsCode кодын енгізіңіз',
        ru: 'Введите код $kGbSmsCode из SMS',
      ),
      hint: LocalizedText(
        kk: '1, 2, 3, 4 сандарын ретімен басыңыз.',
        ru: 'Нажмите цифры 1, 2, 3, 4 по порядку.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'SMS-кодты енгізу',
        ru: 'Ввести код из SMS',
      ),
    ),
    LessonStep(
      id: 'pin_create',
      scene: EntryScene(GbEntryKind.pinCreate),
      expected: ExpectedAction(
        'pin_pad',
        GestureKind.enterText,
        value: 'created',
      ),
      instruction: LocalizedText(
        kk: 'Төрт саннан тұратын ПИН ойлап табыңыз',
        ru: 'Придумайте ПИН из четырёх цифр',
      ),
      hint: LocalizedText(
        kk: 'Кез келген төрт санды басып, есте сақтаңыз.',
        ru: 'Нажмите любые четыре цифры и запомните их.',
      ),
      outcomeLabel: LocalizedText(kk: 'ПИН жасау', ru: 'Создать ПИН'),
    ),
    LessonStep(
      id: 'pin_repeat',
      scene: EntryScene(GbEntryKind.pinRepeat),
      expected: ExpectedAction(
        'pin_pad',
        GestureKind.enterText,
        value: 'match',
      ),
      instruction: LocalizedText(
        kk: 'Сол ПИН-ді қайталаңыз',
        ru: 'Повторите тот же ПИН',
      ),
      hint: LocalizedText(
        kk: 'Сол төрт санды сол ретімен басыңыз.',
        ru: 'Нажмите те же четыре цифры в том же порядке.',
      ),
      outcomeLabel: LocalizedText(kk: 'ПИН-ді қайталау', ru: 'Повторить ПИН'),
    ),
    LessonStep(
      id: 'fingerprint',
      scene: FingerprintScene(),
      expected: ExpectedAction(
        'fp_enable',
        GestureKind.tap,
        alsoAccept: [ExpectedAction('fp_skip', GestureKind.tap)],
      ),
      instruction: LocalizedText(
        kk: 'Саусақ ізін қосыңыз немесе өткізіңіз',
        ru: 'Включите отпечаток или пропустите',
      ),
      hint: LocalizedText(
        kk: '«Қосу» немесе «Өткізу» түймесін басыңыз: екеуі де дұрыс.',
        ru: 'Нажмите «Включить» или «Пропустить»: оба варианта верны.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Саусақ ізі туралы шешім',
        ru: 'Решить про отпечаток',
      ),
    ),
  ],
);
