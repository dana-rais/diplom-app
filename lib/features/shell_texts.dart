import 'package:kadam/core/content/localized_text.dart';

/// Shell strings that are not in the ARB files (plan #6). Every entry has kk
/// and ru; `shell_texts_test.dart` checks completeness. Placeholders in
/// `{braces}` are filled with [ShellTexts.fill].
abstract final class ShellTexts {
  static const moduleExtrasHeader = LocalizedText(
    kk: 'Қосымша материалдар',
    ru: 'Дополнительные материалы',
  );
  static const startHere = LocalizedText(
    kk: 'Осыдан бастаңыз',
    ru: 'Начните здесь',
  );
  static const allDone = LocalizedText(
    kk: 'Барлық сабақ өтілді. Кез келгенін қайталауға болады.',
    ru: 'Все уроки пройдены. Можно повторить любой.',
  );
  static const progressSummary = LocalizedText(
    kk: 'Өтілген сабақ: {done} / {total}',
    ru: 'Пройдено уроков: {done} из {total}',
  );
  static const progressByModule = LocalizedText(
    kk: 'Бөлімдер бойынша',
    ru: 'По разделам',
  );
  static const achievementEarned = LocalizedText(kk: 'Алынды', ru: 'Получено');
  static const achievementLocked = LocalizedText(
    kk: 'Әлі алда',
    ru: 'Ещё впереди',
  );
  static const difficultHint = LocalizedText(
    kk: 'Бұл сабақтарда кеңес керек болды. Уақыт болғанда қайталап көріңіз.',
    ru: 'В этих уроках понадобилась подсказка. Пройдите их ещё раз, когда будет время.',
  );
  static const voiceSpeedLabel = LocalizedText(
    kk: 'Дыбыстау жылдамдығы',
    ru: 'Скорость озвучки',
  );
  static const lessonsOfModule = LocalizedText(kk: 'Сабақтар', ru: 'Уроки');

  static const all = <LocalizedText>[
    moduleExtrasHeader,
    startHere,
    allDone,
    progressSummary,
    progressByModule,
    achievementEarned,
    achievementLocked,
    difficultHint,
    voiceSpeedLabel,
    lessonsOfModule,
  ];

  /// Replaces `{name}` placeholders in [template].
  static String fill(String template, Map<String, Object> values) {
    var out = template;
    values.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }
}
