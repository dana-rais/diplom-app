import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/gb_scenes.dart';
import '../widgets/gb_widgets.dart';

const _service = LocalizedText(
  kk: 'Мекенжай анықтамасы',
  ru: 'Адресная справка',
);
const _applicant = LocalizedText(
  kk: 'Иван Тестов (оқу)',
  ru: 'Иван Тестов (учебный)',
);
const _address = LocalizedText(kk: 'Сынақ көшесі, 1', ru: 'ул. Тестовая, 1');
const _appNo = LocalizedText(kk: '№ 000123 (оқу)', ru: '№ 000123 (учебная)');
const _appLabel = LocalizedText(kk: 'Өтінім', ru: 'Заявка');
const _statusLabel = LocalizedText(kk: 'Күйі', ru: 'Статус');

const orderCertificateLesson = Lesson(
  id: 'govbank.order_certificate',
  title: LocalizedText(kk: 'Анықтама тапсырыс беру', ru: 'Заказ справки'),
  intro: LocalizedText(
    kk: '«Госуслуги-Демода» мекенжай анықтамасына үйден шықпай тапсырыс береміз.',
    ru: 'В «Госуслугах-Демо» закажем адресную справку, не выходя из дома.',
  ),
  summary: LocalizedText(
    kk: 'Сіз анықтамаға тапсырыс беріп, оны аштыңыз. Өтінімді жібермес бұрын деректерді әрқашан тексеріңіз.',
    ru: 'Вы заказали справку и открыли её. Перед отправкой заявки всегда проверяйте данные.',
  ),
  steps: [
    LessonStep(
      id: 'search',
      scene: FieldScene(
        brand: GbBrand.gov,
        title: LocalizedText(kk: 'Қызметті іздеу', ru: 'Поиск услуги'),
        fieldLabel: LocalizedText(kk: 'Іздеу', ru: 'Поиск'),
        placeholder: LocalizedText(
          kk: 'Төмендегі кеңеске басыңыз',
          ru: 'Нажмите на подсказку ниже',
        ),
        value: LocalizedText(kk: 'мекенжай анықтамасы', ru: 'адресная справка'),
        chipId: 'search_chip',
      ),
      expected: ExpectedAction('search_chip', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Мекенжай анықтамасы» кеңесіне басыңыз',
        ru: 'Нажмите на подсказку «адресная справка»',
      ),
      hint: LocalizedText(
        kk: 'Іздеу жолының астындағы кеңес.',
        ru: 'Подсказка под строкой поиска.',
      ),
      outcomeLabel: LocalizedText(kk: 'Қызметті табу', ru: 'Найти услугу'),
    ),
    LessonStep(
      id: 'pick',
      scene: MenuScene(
        brand: GbBrand.gov,
        title: LocalizedText(kk: 'Табылды', ru: 'Найдено'),
        items: [
          GbItem('svc_address', _service, Icons.home_work),
          GbItem(
            'svc_pension',
            LocalizedText(
              kk: 'Зейнетақы жарналары туралы анықтама',
              ru: 'Справка о пенсионных отчислениях',
            ),
            Icons.description,
          ),
        ],
      ),
      expected: ExpectedAction('svc_address', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Мекенжай анықтамасын» таңдаңыз',
        ru: 'Выберите «Адресная справка»',
      ),
      hint: LocalizedText(
        kk: 'Тізімнің бірінші жолын басыңыз.',
        ru: 'Нажмите на первую строку списка.',
      ),
      outcomeLabel: LocalizedText(kk: 'Қызметті таңдау', ru: 'Выбрать услугу'),
    ),
    LessonStep(
      id: 'order',
      scene: ResultScene(
        brand: GbBrand.gov,
        title: _service,
        icon: Icons.list_alt,
        rows: [
          GbRow(
            LocalizedText(kk: '1-қадам', ru: 'Шаг 1'),
            LocalizedText(kk: 'Тапсырыс беру', ru: 'Заказать'),
          ),
          GbRow(
            LocalizedText(kk: '2-қадам', ru: 'Шаг 2'),
            LocalizedText(kk: 'Деректерді тексеру', ru: 'Проверить данные'),
          ),
          GbRow(
            LocalizedText(kk: '3-қадам', ru: 'Шаг 3'),
            LocalizedText(kk: 'Анықтама алу', ru: 'Получить справку'),
          ),
        ],
        buttonId: 'order',
        buttonLabel: LocalizedText(kk: 'Тапсырыс беру', ru: 'Заказать'),
      ),
      expected: ExpectedAction('order', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Тапсырыс беру» түймесін басыңыз',
        ru: 'Нажмите «Заказать»',
      ),
      hint: LocalizedText(
        kk: 'Өтінім қадамдарының астындағы үлкен түйме.',
        ru: 'Большая кнопка под шагами заявки.',
      ),
      outcomeLabel: LocalizedText(kk: 'Өтінімді бастау', ru: 'Начать заявку'),
    ),
    LessonStep(
      id: 'confirm',
      scene: ConfirmScene(
        brand: GbBrand.gov,
        title: LocalizedText(
          kk: 'Жібермес бұрын тексеріңіз',
          ru: 'Проверьте перед отправкой',
        ),
        rows: [
          GbRow(LocalizedText(kk: 'Қызмет', ru: 'Услуга'), _service, marker: 1),
          GbRow(
            LocalizedText(kk: 'Өтініш беруші', ru: 'Заявитель'),
            _applicant,
            marker: 2,
          ),
          GbRow(LocalizedText(kk: 'Мекенжай', ru: 'Адрес'), _address),
        ],
        note: LocalizedText(
          kk: 'Тексеріңіз: 1 — қандай анықтама, 2 — кімнің атына. Дұрыс па?',
          ru: 'Проверьте: 1 — какая справка, 2 — на чьё имя. Всё верно?',
        ),
        actionId: 'submit',
        actionLabel: LocalizedText(
          kk: 'Өтінімді жіберу',
          ru: 'Отправить заявку',
        ),
        editId: 'edit',
        editLabel: LocalizedText(kk: 'Өзгерту', ru: 'Изменить'),
      ),
      expected: ExpectedAction('submit', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Деректерді тексеріп, «Жіберуді» басыңыз',
        ru: 'Проверьте данные и нажмите «Отправить»',
      ),
      hint: LocalizedText(
        kk: '1 және 2 белгілерін тексеріп, «Өтінімді жіберу» түймесін басыңыз.',
        ru: 'Сверьте метки 1 и 2, затем «Отправить заявку».',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Тексеріп жіберу',
        ru: 'Проверить и отправить',
      ),
    ),
    LessonStep(
      id: 'status',
      scene: ResultScene(
        brand: GbBrand.gov,
        title: LocalizedText(kk: 'Өтінім қабылданды', ru: 'Заявка принята'),
        icon: Icons.hourglass_top,
        rows: [
          GbRow(_appLabel, _appNo),
          GbRow(_statusLabel, LocalizedText(kk: 'Өңделуде', ru: 'В работе')),
        ],
        buttonId: 'check_status',
        buttonLabel: LocalizedText(kk: 'Күйін тексеру', ru: 'Проверить статус'),
      ),
      expected: ExpectedAction('check_status', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Күйін тексеру» түймесін басыңыз',
        ru: 'Нажмите «Проверить статус»',
      ),
      hint: LocalizedText(
        kk: 'Төменгі үлкен түйме: «Күйін тексеру».',
        ru: 'Большая кнопка внизу: «Проверить статус».',
      ),
      outcomeLabel: LocalizedText(kk: 'Күйін білу', ru: 'Узнать статус'),
    ),
    LessonStep(
      id: 'open_cert',
      scene: ResultScene(
        brand: GbBrand.gov,
        title: LocalizedText(kk: 'Анықтама дайын', ru: 'Справка готова'),
        icon: Icons.check_circle,
        rows: [
          GbRow(_appLabel, _appNo),
          GbRow(_statusLabel, LocalizedText(kk: 'Дайын', ru: 'Готово')),
        ],
        buttonId: 'open_cert',
        buttonLabel: LocalizedText(kk: 'Анықтаманы ашу', ru: 'Открыть справку'),
      ),
      expected: ExpectedAction('open_cert', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Күйі «Дайын». «Анықтаманы ашуды» басыңыз',
        ru: 'Статус «Готово». Нажмите «Открыть справку»',
      ),
      hint: LocalizedText(
        kk: 'Төменгі үлкен түйме: «Анықтаманы ашу».',
        ru: 'Большая кнопка внизу: «Открыть справку».',
      ),
      outcomeLabel: LocalizedText(kk: 'Анықтаманы ашу', ru: 'Открыть справку'),
    ),
    LessonStep(
      id: 'show_cert',
      scene: ResultScene(
        brand: GbBrand.gov,
        title: _service,
        icon: Icons.verified,
        rows: [
          GbRow(LocalizedText(kk: 'Кімге', ru: 'Кому'), _applicant),
          GbRow(LocalizedText(kk: 'Мекенжай', ru: 'Адрес'), _address),
        ],
        stamp: LocalizedText(
          kk: 'ҮЛГІ: оқу анықтамасы, шын емес',
          ru: 'ОБРАЗЕЦ: учебная справка, не настоящая',
        ),
        buttonId: 'show_cert',
        buttonLabel: LocalizedText(
          kk: 'Анықтаманы көрсету',
          ru: 'Показать справку',
        ),
      ),
      expected: ExpectedAction('show_cert', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Анықтаманы көрсету» түймесін басыңыз',
        ru: 'Нажмите «Показать справку»',
      ),
      hint: LocalizedText(
        kk: 'Төменгі үлкен түйме: «Анықтаманы көрсету».',
        ru: 'Большая кнопка внизу: «Показать справку».',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Анықтаманы көрсету',
        ru: 'Показать справку',
      ),
    ),
  ],
);
