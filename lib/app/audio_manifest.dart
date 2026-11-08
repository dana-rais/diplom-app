import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../core/audio/feedback_service.dart';
import '../core/audio/ui_voice_lines.dart';
import '../core/content/catalog.dart';
import '../core/content/localized_text.dart';
import '../core/content/voice_keys.dart';
import '../features/shell_voice_lines.dart';
import '../l10n/generated/app_localizations.dart';

/// Path pattern of a voice file; `{lang}` is `kk`/`ru`, `{key}` a voice key.
const kAudioPathPattern = 'assets/audio/{lang}/{key}.mp3';

/// Languages that need a recording for every key.
const kAudioLanguages = ['kk', 'ru'];

/// Builds the list of every voice key the app can play, with its kk/ru text.
///
/// Uses the SAME key functions as the engine (introKey / stepKey / hintKey /
/// summaryKey), the lessons' `extraVoice`, [coreUiVoiceLines] and
/// [shellVoiceLines], so it cannot drift from what is actually requested.
List<Map<String, Object?>> buildAudioEntries(ModuleCatalog catalog) {
  final entries = <Map<String, Object?>>[];
  void add(String key, String source, String kk, String ru) {
    entries.add({
      'key': key,
      'source': source,
      'text': {'kk': kk, 'ru': ru},
    });
  }

  for (final lesson in catalog.allLessons) {
    add(introKey(lesson), 'lesson.intro', lesson.intro.kk, lesson.intro.ru);
    for (final s in lesson.steps) {
      add(
        stepKey(lesson, s),
        'lesson.step',
        s.instruction.kk,
        s.instruction.ru,
      );
      add(hintKey(lesson, s), 'lesson.hint', s.hint.kk, s.hint.ru);
    }
    add(
      summaryKey(lesson),
      'lesson.summary',
      lesson.summary.kk,
      lesson.summary.ru,
    );
    for (final v in lesson.extraVoice) {
      add(v.key, 'lesson.extra', v.text.kk, v.text.ru);
    }
  }
  final kk = lookupAppLocalizations(const Locale('kk'));
  final ru = lookupAppLocalizations(const Locale('ru'));
  for (final v in coreUiVoiceLines) {
    add(
      v.key,
      'ui.core',
      v.text(kk, AppLanguage.kk),
      v.text(ru, AppLanguage.ru),
    );
  }
  for (final v in shellVoiceLines) {
    add(
      v.key,
      'ui.shell',
      v.text(kk, AppLanguage.kk),
      v.text(ru, AppLanguage.ru),
    );
  }
  return entries;
}

/// The manifest as a JSON-encodable map (stable order, version 1).
Map<String, Object?> buildAudioManifest(ModuleCatalog catalog) => {
  'version': 1,
  'format': 'mp3',
  'pathPattern': kAudioPathPattern,
  'languages': kAudioLanguages,
  'sfx': [kSuccessSfxPath],
  'entries': buildAudioEntries(catalog),
};

/// Canonical file content of `tool/audio/audio_manifest.json`.
String encodeAudioManifest(ModuleCatalog catalog) =>
    '${const JsonEncoder.withIndent('  ').convert(buildAudioManifest(catalog))}\n';
