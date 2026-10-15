import 'package:flutter/widgets.dart';

import '../core/app/language_of.dart';
import '../core/content/localized_text.dart';

/// Chrome strings of the lesson engine that are not in ARB (plan #6).
abstract final class EngineTexts {
  /// Semantics label of the simulator scene area.
  static const sceneLabel = LocalizedText(
    kk: 'Оқу сахнасы',
    ru: 'Учебная сцена',
  );

  /// Semantics label of the instruction panel.
  static const panelLabel = LocalizedText(kk: 'Тапсырма', ru: 'Задание');

  /// Semantics label of the pointing finger (help level 3).
  static const fingerLabel = LocalizedText(
    kk: 'Саусақ қайда басу керегін көрсетеді',
    ru: 'Палец показывает, куда нажать',
  );

  /// Semantics label of the highlight ring (help level 2).
  static const highlightLabel = LocalizedText(
    kk: 'Ерекшеленген орын',
    ru: 'Подсвеченное место',
  );

  /// Semantics label of the success card.
  static const successLabel = LocalizedText(
    kk: 'Қадам орындалды',
    ru: 'Шаг выполнен',
  );

  static const all = <LocalizedText>[
    sceneLabel,
    panelLabel,
    fingerLabel,
    highlightLabel,
    successLabel,
  ];
}

extension EngineTextsOf on BuildContext {
  String et(LocalizedText t) => t.resolve(appLanguage);
}
