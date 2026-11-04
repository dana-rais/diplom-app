import 'package:kadam/core/audio/ui_voice_lines.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

/// Voice lines of the shell screens (Home and onboarding). The audio manifest
/// (P8) is built from these.
const shellVoiceLines = <UiVoiceLine>[
  UiVoiceLine('shell.home', _home),
  UiVoiceLine('onb.welcome', _welcome),
  UiVoiceLine('onb.text', _text),
  UiVoiceLine('onb.voice', _voice),
  UiVoiceLine('onb.voice_demo', _voiceDemo),
  UiVoiceLine('onb.theme', _theme),
  UiVoiceLine('onb.safe', _safe),
  UiVoiceLine('onb.first_tap', _firstTap),
];

String _home(AppLocalizations l, AppLanguage lang) =>
    '${l.greeting} ${l.homeSubtitle}';

String _welcome(AppLocalizations l, AppLanguage lang) =>
    '${l.onbWelcome} ${l.onbChooseLanguage}';

String _text(AppLocalizations l, AppLanguage lang) =>
    '${l.onbTextQuestion} ${l.onbTextBody}';

String _voice(AppLocalizations l, AppLanguage lang) => l.onbVoiceQuestion;

String _voiceDemo(AppLocalizations l, AppLanguage lang) => l.previewText;

String _theme(AppLocalizations l, AppLanguage lang) => l.onbThemeQuestion;

String _safe(AppLocalizations l, AppLanguage lang) =>
    '${l.onbSafeTitle}. ${l.onbSafeBody}';

String _firstTap(AppLocalizations l, AppLanguage lang) =>
    '${l.onbFirstTapTitle}. ${l.onbFirstTapButton}';
