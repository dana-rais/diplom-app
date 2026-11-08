import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/audio/ui_voice_lines.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/validation.dart';
import 'package:kadam/core/content/voice_keys.dart';
import 'package:kadam/features/progress/achievements.dart';
import 'package:kadam/features/shell_voice_lines.dart';

const _expectedLessons = {
  'gestures': [
    'gestures.tap',
    'gestures.double_tap',
    'gestures.long_press',
    'gestures.swipe',
    'gestures.scroll',
    'gestures.pinch_zoom',
    'gestures.drag',
  ],
  'messenger': [
    'messenger.send_text',
    'messenger.call_contact',
    'messenger.incoming_call',
    'messenger.voice_message',
    'messenger.send_photo',
  ],
  'govbank': [
    'govbank.bank_login',
    'govbank.pay_utilities',
    'govbank.order_certificate',
  ],
  'cyber': [
    'cyber.bank_call',
    'cyber.sms_link',
    'cyber.grandson_message',
    'cyber.prize',
    'cyber.police_call',
    'cyber.remote_app',
  ],
};

void main() {
  final catalog = buildCatalog();

  test('modules are in Home order with the fixed lesson ids', () {
    expect(catalog.modules.map((m) => m.id), _expectedLessons.keys.toList());
    for (final m in catalog.modules) {
      expect(
        m.lessons.map((l) => l.id).toSet(),
        _expectedLessons[m.id]!.toSet(),
        reason: m.id,
      );
    }
  });

  test('every module passes validateModule', () {
    for (final m in allModules) {
      expect(validateModule(m), isEmpty, reason: m.id);
    }
  });

  test('module, lesson and extra ids are unique across the catalog', () {
    final lessons = catalog.allLessons.map((l) => l.id).toList();
    expect(lessons.toSet().length, lessons.length);
    final modules = catalog.modules.map((m) => m.id).toList();
    expect(modules.toSet().length, modules.length);
    final extras = [
      for (final m in catalog.modules) ...m.extras.map((e) => e.id),
    ];
    expect(extras.toSet().length, extras.length);
  });

  test('voice keys are unique across all modules and UI lines', () {
    final keys = <String>[];
    for (final l in catalog.allLessons) {
      keys
        ..add(introKey(l))
        ..add(summaryKey(l));
      for (final s in l.steps) {
        keys
          ..add(stepKey(l, s))
          ..add(hintKey(l, s));
      }
      keys.addAll(l.extraVoice.map((v) => v.key));
    }
    keys
      ..addAll(coreUiVoiceLines.map((v) => v.key))
      ..addAll(shellVoiceLines.map((v) => v.key));
    final seen = <String>{};
    for (final k in keys) {
      expect(seen.add(k), isTrue, reason: 'duplicate voice key $k');
      expect(kVoiceKeyPattern.hasMatch(k), isTrue, reason: k);
    }
  });

  test('achievement ids resolve against real lessons and modules', () {
    expect(catalog.lessonById('messenger.call_contact'), isNotNull);
    expect(catalog.lessonById('govbank.pay_utilities'), isNotNull);
    expect(
      catalog.modules.map((m) => m.id),
      containsAll(['gestures', 'cyber']),
    );
    final all = catalog.allLessons.map((l) => l.id).toSet();
    expect(
      earnedAchievements(catalog, all.contains),
      Achievement.values.toSet(),
    );
    expect(earnedAchievements(catalog, (_) => false), isEmpty);
  });

  test('every step expects a known gesture and ids look sane', () {
    for (final l in catalog.allLessons) {
      for (final s in l.steps) {
        expect(s.expected.targetId, isNotEmpty, reason: '${l.id}.${s.id}');
        for (final a in s.expected.alsoAccept) {
          expect(a.targetId, isNotEmpty);
        }
        if (s.expected.kind == GestureKind.next) {
          expect(s.expected.targetId, kNextTarget, reason: '${l.id}.${s.id}');
        }
        if (s.expected.targetId == kPanelActionTarget) {
          expect(s.panelAction, isNotNull, reason: '${l.id}.${s.id}');
        }
      }
    }
  });
}
