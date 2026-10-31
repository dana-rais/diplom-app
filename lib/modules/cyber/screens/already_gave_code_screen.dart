import 'package:flutter/material.dart';
import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';
import 'package:kadam/core/widgets/app_card.dart';

import 'extra_scaffold.dart';

const alreadyGaveCodeTitle = LocalizedText(
  kk: 'Код беріп қойсаңыз, не істеу керек',
  ru: 'Что делать, если уже отдали код',
);

const _calm = LocalizedText(
  kk: 'Ұялатын ештеңе жоқ: бұл көпшілікке болады. Бірнеше қадам жасайық.',
  ru: 'Стыдиться нечего: такое случается со многими. Сделайте несколько шагов.',
);

const _steps = <LocalizedText>[
  LocalizedText(
    kk:
        'Дереу картаның артындағы нөмір бойынша банкке қоңырау шалып, '
        'картаны бұғаттауды сұраңыз.',
    ru:
        'Сразу позвоните в банк по номеру на обратной стороне карты и '
        'попросите заблокировать карту.',
  ),
  LocalizedText(
    kk: 'Енді ешқандай код айтпаңыз және сілтемелерге өтпеңіз.',
    ru: 'Больше не называйте кодов и не переходите по ссылкам.',
  ),
  LocalizedText(
    kk: 'Жақындарыңызға айтыңыз — бірге сенімдірек.',
    ru: 'Расскажите близким — вместе спокойнее.',
  ),
  LocalizedText(
    kk:
        'Полицияға өтініш жазыңыз: жақындарыңыз немесе банк қызметкері '
        'көмектеседі.',
    ru:
        'Напишите заявление в полицию: близкие или сотрудник банка '
        'помогут.',
  ),
];

const _hotlinesTitle = LocalizedText(
  kk: 'Қайнар желі нөмірлері',
  ru: 'Телефоны горячих линий',
);

const _hotlines = LocalizedText(
  kk:
      'Демо Банк: 8 000 000 00 00 (оқу нөмірі)\n'
      'Полиция-Демо: 000 (оқу нөмірі)\n'
      'Нағыз нөмірлерді өз банкіңізден нақтылаңыз.',
  ru:
      'Демо Банк: 8 000 000 00 00 (учебный номер)\n'
      'Полиция-Демо: 000 (учебный номер)\n'
      'Настоящие номера уточните у своего банка.',
);

/// Extra `cyber.already_gave_code`.
class AlreadyGaveCodeScreen extends StatelessWidget {
  const AlreadyGaveCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final t = context.tokens;
    final body = AppTypography.bodyL.copyWith(color: t.onSurface);
    return CyberExtraScaffold(
      title: alreadyGaveCodeTitle.resolve(lang),
      children: [
        AppCard(
          color: t.neutralFeedback,
          borderColor: t.neutralBorder,
          child: Text(_calm.resolve(lang), style: body),
        ),
        const SizedBox(height: AppSizes.s16),
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppTypography.label.copyWith(color: t.onPrimary),
                  ),
                ),
                const SizedBox(width: AppSizes.s12),
                Expanded(child: Text(_steps[i].resolve(lang), style: body)),
              ],
            ),
          ),
        const SizedBox(height: AppSizes.s4),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _hotlinesTitle.resolve(lang),
                style: AppTypography.label.copyWith(color: t.onSurface),
              ),
              const SizedBox(height: AppSizes.s8),
              Text(_hotlines.resolve(lang), style: body),
            ],
          ),
        ),
      ],
    );
  }
}
