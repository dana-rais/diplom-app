import 'package:flutter/material.dart';
import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/secondary_button.dart';

import '../content/cases.dart';
import 'already_gave_code_screen.dart';
import 'extra_scaffold.dart';

const memoTitle = LocalizedText(
  kk: 'Жадынама: алаяқтардан қорғану',
  ru: 'Памятка: как не попасться мошенникам',
);

const _doubt = LocalizedText(
  kk:
      'Күмән туса — тұтқаны қойыңыз да, жақындарыңызға немесе картадағы '
      'нөмір бойынша банкке қоңырау шалыңыз.',
  ru:
      'Сомневаетесь — положите трубку и позвоните близким или в банк по '
      'номеру на карте.',
);

/// Extra `cyber.memo`: every rule of the module on one screen.
class CyberMemoScreen extends StatelessWidget {
  const CyberMemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final t = context.tokens;
    return CyberExtraScaffold(
      title: memoTitle.resolve(lang),
      children: [
        AppCard(
          color: t.primaryContainer,
          borderColor: t.primaryContainerBorder,
          child: Text(
            _doubt.resolve(lang),
            style: AppTypography.bodyL.copyWith(
              color: t.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        for (var i = 0; i < cyberCases.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s12),
            child: AppCard(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cyberCases[i].title.resolve(lang),
                          style: AppTypography.small.copyWith(
                            color: t.onSurface2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.s4),
                        Text(
                          cyberCases[i].rule.resolve(lang),
                          style: AppTypography.bodyL.copyWith(
                            color: t.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSizes.s4),
        SecondaryButton(
          label: alreadyGaveCodeTitle.resolve(lang),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AlreadyGaveCodeScreen(),
            ),
          ),
        ),
      ],
    );
  }
}
