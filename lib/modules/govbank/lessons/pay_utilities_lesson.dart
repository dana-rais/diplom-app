import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';

import '../scenes/gb_scenes.dart';
import '../widgets/gb_widgets.dart';

const _supplier = LocalizedText(
  kk: 'Жарық · ЭнергоСбыт-Демо',
  ru: 'Свет · ЭнергоСбыт-Демо',
);
const _account = LocalizedText(kk: '000 123 456', ru: '000 123 456');
const _amount = LocalizedText(kk: '4 520 ₸', ru: '4 520 ₸');
const _accountLabel = LocalizedText(kk: 'Жеке шот', ru: 'Лицевой счёт');
const _payTitle = LocalizedText(kk: 'Жарық төлемі', ru: 'Оплата за свет');

const payUtilitiesLesson = Lesson(
  id: 'govbank.pay_utilities',
  title: LocalizedText(
    kk: 'Коммуналдық қызметті төлеу',
    ru: 'Оплата коммунальных услуг',
  ),
  intro: LocalizedText(
    kk: '«Демо Банкте» жарық үшін төлейміз. Ең бастысы: төлемнің алдында алушы мен соманы тексеру.',
    ru: 'Оплатим свет в «Демо Банке». Главное: перед оплатой проверить получателя и сумму.',
  ),
  summary: LocalizedText(
    kk: 'Сіз жарық үшін төледіңіз. Төлемнің алдында әрқашан алушы мен соманы тексеріңіз.',
    ru: 'Вы оплатили свет. Перед оплатой всегда проверяйте получателя и сумму.',
  ),
  steps: [
    LessonStep(
      id: 'payments',
      scene: MenuScene(
        brand: GbBrand.bank,
        balanceLabel: LocalizedText(kk: 'Негізгі шот', ru: 'Основной счёт'),
        balance: '125 000 ₸',
        items: [
          GbItem(
            'payments',
            LocalizedText(kk: 'Төлемдер', ru: 'Платежи'),
            Icons.payments,
          ),
          GbItem(
            'transfers',
            LocalizedText(kk: 'Аударымдар', ru: 'Переводы'),
            Icons.swap_horiz,
          ),
        ],
      ),
      expected: ExpectedAction('payments', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Төлемдер» түймесін басыңыз',
        ru: 'Нажмите «Платежи»',
      ),
      hint: LocalizedText(
        kk: 'Басты беттегі бірінші түйме: «Төлемдер».',
        ru: 'Первая кнопка на главном экране: «Платежи».',
      ),
      outcomeLabel: LocalizedText(kk: 'Төлемдерді ашу', ru: 'Открыть платежи'),
    ),
    LessonStep(
      id: 'utilities',
      scene: MenuScene(
        brand: GbBrand.bank,
        title: LocalizedText(kk: 'Төлемдер', ru: 'Платежи'),
        items: [
          GbItem(
            'utilities',
            LocalizedText(
              kk: 'Коммуналдық қызметтер',
              ru: 'Коммунальные услуги',
            ),
            Icons.home,
          ),
          GbItem(
            'mobile',
            LocalizedText(kk: 'Мобильді байланыс', ru: 'Мобильная связь'),
            Icons.phone_android,
          ),
        ],
      ),
      expected: ExpectedAction('utilities', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Коммуналдық қызметтерді» таңдаңыз',
        ru: 'Выберите «Коммунальные услуги»',
      ),
      hint: LocalizedText(
        kk: '«Коммуналдық» деген сөзі бар жолды табыңыз.',
        ru: 'Найдите строку со словом «Коммунальные».',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Коммуналдық қызметтерді таңдау',
        ru: 'Выбрать коммунальные услуги',
      ),
    ),
    LessonStep(
      id: 'service',
      scene: MenuScene(
        brand: GbBrand.bank,
        title: LocalizedText(kk: 'Коммуналдық', ru: 'Коммунальные'),
        items: [
          GbItem(
            'service_light',
            LocalizedText(kk: 'Жарық', ru: 'Свет'),
            Icons.lightbulb,
          ),
          GbItem(
            'service_water',
            LocalizedText(kk: 'Су', ru: 'Вода'),
            Icons.water_drop,
          ),
          GbItem(
            'service_gas',
            LocalizedText(kk: 'Газ', ru: 'Газ'),
            Icons.local_fire_department,
          ),
        ],
      ),
      expected: ExpectedAction('service_light', GestureKind.tap),
      instruction: LocalizedText(
        kk: '«Жарықты» таңдаңыз',
        ru: 'Выберите «Свет»',
      ),
      hint: LocalizedText(
        kk: 'Шам белгісі бар «Жарық» жолын басыңыз.',
        ru: 'Нажмите на строку «Свет» с лампочкой.',
      ),
      outcomeLabel: LocalizedText(kk: 'Жарықты таңдау', ru: 'Выбрать свет'),
    ),
    LessonStep(
      id: 'account',
      scene: FieldScene(
        brand: GbBrand.bank,
        title: _payTitle,
        caption: _supplier,
        fieldLabel: _accountLabel,
        placeholder: LocalizedText(
          kk: 'Төмендегі нөмірге басыңыз',
          ru: 'Нажмите на номер ниже',
        ),
        value: _account,
        chipId: 'account_chip',
      ),
      expected: ExpectedAction('account_chip', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Жеке шотқа басыңыз',
        ru: 'Нажмите на лицевой счёт',
      ),
      hint: LocalizedText(
        kk: 'Өрістің астындағы 000 123 456 нөміріне басыңыз.',
        ru: 'Нажмите на номер 000 123 456 под полем.',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Жеке шотты көрсету',
        ru: 'Указать лицевой счёт',
      ),
    ),
    LessonStep(
      id: 'amount',
      scene: FieldScene(
        brand: GbBrand.bank,
        title: _payTitle,
        caption: _supplier,
        fieldLabel: LocalizedText(kk: 'Сома', ru: 'Сумма'),
        placeholder: LocalizedText(
          kk: 'Төмендегі сомаға басыңыз',
          ru: 'Нажмите на сумму ниже',
        ),
        value: _amount,
        chipId: 'amount_chip',
      ),
      expected: ExpectedAction('amount_chip', GestureKind.tap),
      instruction: LocalizedText(
        kk: '4 520 ₸ сомасына басыңыз',
        ru: 'Нажмите на сумму 4 520 ₸',
      ),
      hint: LocalizedText(
        kk: 'Өрістің астындағы 4 520 ₸ жолына басыңыз.',
        ru: 'Нажмите на строку 4 520 ₸ под полем.',
      ),
      outcomeLabel: LocalizedText(kk: 'Соманы көрсету', ru: 'Указать сумму'),
    ),
    LessonStep(
      id: 'confirm',
      scene: ConfirmScene(
        brand: GbBrand.bank,
        title: LocalizedText(
          kk: 'Төлемнің алдында тексеріңіз',
          ru: 'Проверьте перед оплатой',
        ),
        rows: [
          GbRow(
            LocalizedText(kk: 'Алушы', ru: 'Получатель'),
            _supplier,
            marker: 1,
          ),
          GbRow(_accountLabel, _account),
          GbRow(LocalizedText(kk: 'Сома', ru: 'Сумма'), _amount, marker: 2),
        ],
        note: LocalizedText(
          kk: 'Тексеріңіз: 1 — кімге төлейміз, 2 — қанша. Дұрыс па?',
          ru: 'Проверьте: 1 — кому платим, 2 — сколько. Всё верно?',
        ),
        actionId: 'pay',
        actionLabel: LocalizedText(kk: '4 520 ₸ төлеу', ru: 'Оплатить 4 520 ₸'),
        editId: 'edit',
        editLabel: LocalizedText(kk: 'Өзгерту', ru: 'Изменить'),
      ),
      expected: ExpectedAction('pay', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Алушы мен соманы тексеріп, «Төлеуді» басыңыз',
        ru: 'Проверьте получателя и сумму, затем «Оплатить»',
      ),
      hint: LocalizedText(
        kk: '1 және 2 белгілерін тексеріп, «Төлеу» түймесін басыңыз.',
        ru: 'Сверьте метки 1 и 2, затем нажмите «Оплатить».',
      ),
      outcomeLabel: LocalizedText(
        kk: 'Тексеріп төлеу',
        ru: 'Проверить и оплатить',
      ),
    ),
    LessonStep(
      id: 'receipt',
      scene: ResultScene(
        brand: GbBrand.bank,
        title: LocalizedText(kk: 'Төлем өтті', ru: 'Оплата прошла'),
        icon: Icons.check_circle,
        rows: [
          GbRow(LocalizedText(kk: 'Алушы', ru: 'Получатель'), _supplier),
          GbRow(LocalizedText(kk: 'Сома', ru: 'Сумма'), _amount),
          GbRow(
            LocalizedText(kk: 'Түбіртек', ru: 'Квитанция'),
            LocalizedText(kk: '№ 000001 (оқу)', ru: '№ 000001 (учебная)'),
          ),
        ],
        buttonId: 'receipt_done',
        buttonLabel: LocalizedText(kk: 'Дайын', ru: 'Готово'),
      ),
      expected: ExpectedAction('receipt_done', GestureKind.tap),
      instruction: LocalizedText(
        kk: 'Түбіртекті қарап, «Дайын» басыңыз',
        ru: 'Посмотрите квитанцию и нажмите «Готово»',
      ),
      hint: LocalizedText(
        kk: 'Төменгі үлкен түйме: «Дайын».',
        ru: 'Большая кнопка внизу: «Готово».',
      ),
      outcomeLabel: LocalizedText(kk: 'Түбіртек алу', ru: 'Получить квитанцию'),
    ),
  ],
);
