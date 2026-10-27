import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

import '../widgets/gb_widgets.dart';

/// The code the training SMS contains.
const kGbSmsCode = '1234';

/// Training notification shade with the bank SMS (tap it) and a decoy.
class SmsShadeScene extends SceneSpec {
  const SmsShadeScene();

  static const _title = LocalizedText(kk: 'Хабарландырулар', ru: 'Уведомления');
  static const _smsFrom = LocalizedText(
    kk: 'SMS · Демо Банк',
    ru: 'SMS · Демо Банк',
  );
  static const _smsBody = LocalizedText(
    kk: 'Кіру коды: $kGbSmsCode. Ешкімге айтпаңыз.',
    ru: 'Код для входа: $kGbSmsCode. Никому не говорите.',
  );
  static const _otherFrom = LocalizedText(kk: 'Ауа райы', ru: 'Погода');
  static const _otherBody = LocalizedText(
    kk: 'Бүгін күн ашық.',
    ru: 'Сегодня ясно.',
  );

  @override
  Widget build(BuildContext context, SceneContext ctx) => GbPage(
    ctx: ctx,
    title: _title,
    children: [
      SimTarget(
        id: 'sms',
        child: GbTile(
          title: ctx.t(_smsFrom),
          subtitle: ctx.t(_smsBody),
          icon: Icons.sms,
          onTap: () => ctx.report(const UserAction('sms', GestureKind.tap)),
        ),
      ),
      const SizedBox(height: AppSizes.s8),
      SimTarget(
        id: 'notif_weather',
        child: GbTile(
          title: ctx.t(_otherFrom),
          subtitle: ctx.t(_otherBody),
          icon: Icons.wb_sunny,
          onTap: () =>
              ctx.report(const UserAction('notif_weather', GestureKind.tap)),
        ),
      ),
    ],
  );
}

enum GbEntryKind { smsCode, pinCreate, pinRepeat }

/// Code / PIN entry on a 72 dp pad. The pad is ONE `SimTarget`.
///
/// - smsCode: 4 digits equal to [kGbSmsCode] -> `enterText` value `1234`,
///   anything else -> `enterText` with the typed digits (never matches).
/// - pinCreate: stores the PIN (`setData('pin')`) -> `enterText` `created`.
/// - pinRepeat: compares with the stored PIN -> `enterText` `match` or
///   `mismatch` (a gentle notice, the entry is cleared, no red cross).
class EntryScene extends SceneSpec {
  const EntryScene(this.kind);

  final GbEntryKind kind;

  String get targetId => kind == GbEntryKind.smsCode ? 'code_pad' : 'pin_pad';

  @override
  Widget build(BuildContext context, SceneContext ctx) => _EntryView(
    // A fresh state per step: pin_create and pin_repeat share this widget.
    key: ValueKey('${ctx.lesson.id}/${ctx.step.id}'),
    kind: kind,
    targetId: targetId,
    ctx: ctx,
  );
}

class _EntryView extends StatefulWidget {
  const _EntryView({
    super.key,
    required this.kind,
    required this.targetId,
    required this.ctx,
  });

  final GbEntryKind kind;
  final String targetId;
  final SceneContext ctx;

  @override
  State<_EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<_EntryView> {
  static const _titles = {
    GbEntryKind.smsCode: LocalizedText(
      kk: 'SMS-тегі кодты енгізіңіз',
      ru: 'Введите код из SMS',
    ),
    GbEntryKind.pinCreate: LocalizedText(
      kk: 'ПИН-код ойлап табыңыз',
      ru: 'Придумайте ПИН-код',
    ),
    GbEntryKind.pinRepeat: LocalizedText(
      kk: 'ПИН-кодты қайталаңыз',
      ru: 'Повторите ПИН-код',
    ),
  };
  static const _wrongCode = LocalizedText(
    kk: 'Бұл код сәйкес келмеді. SMS-тегі кодты қайта қараңыз.',
    ru: 'Этот код не подошёл. Посмотрите код в SMS ещё раз.',
  );
  static const _mismatch = LocalizedText(
    kk: 'ПИН сәйкес келмеді. Қорқатын ештеңе жоқ, қайта енгізіңіз.',
    ru: 'ПИН не совпал. Ничего страшного, введите его ещё раз.',
  );
  static const _typed = LocalizedText(
    kk: 'Енгізілген сандар',
    ru: 'Введено цифр',
  );
  static const _back = LocalizedText(kk: 'Өшіру', ru: 'Стереть');

  String _digits = '';
  bool _showNotice = false;

  SceneContext get _ctx => widget.ctx;

  void _onDigit(String d) {
    if (_digits.length >= 4) return;
    final next = _digits + d;
    if (next.length < 4) {
      setState(() {
        _digits = next;
        _showNotice = false;
      });
      _ctx.report(UserAction(widget.targetId, GestureKind.progress));
      return;
    }
    _complete(next);
  }

  void _onBack() {
    if (_digits.isEmpty) return;
    setState(() {
      _digits = _digits.substring(0, _digits.length - 1);
      _showNotice = false;
    });
    _ctx.report(UserAction(widget.targetId, GestureKind.progress));
  }

  void _complete(String code) {
    final id = widget.targetId;
    switch (widget.kind) {
      case GbEntryKind.smsCode:
        if (code == kGbSmsCode) {
          setState(() => _digits = code);
        } else {
          setState(() {
            _digits = '';
            _showNotice = true;
          });
        }
        _ctx.report(UserAction(id, GestureKind.enterText, value: code));
      case GbEntryKind.pinCreate:
        _ctx.setData('pin', code);
        setState(() => _digits = code);
        _ctx.report(UserAction(id, GestureKind.enterText, value: 'created'));
      case GbEntryKind.pinRepeat:
        final stored = _ctx.data('pin');
        final ok = stored == null || stored == code;
        if (ok) {
          setState(() => _digits = code);
        } else {
          setState(() {
            _digits = '';
            _showNotice = true;
          });
        }
        _ctx.report(
          UserAction(
            id,
            GestureKind.enterText,
            value: ok ? 'match' : 'mismatch',
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = _ctx;
    return GbPage(
      ctx: ctx,
      title: _titles[widget.kind],
      children: [
        GbDots(
          digits: _digits,
          reveal: widget.kind == GbEntryKind.smsCode,
          semanticsLabel: '${ctx.t(_typed)}: ${_digits.length} / 4',
        ),
        const SizedBox(height: AppSizes.s8),
        if (_showNotice) ...[
          GbNotice(
            text: ctx.t(
              widget.kind == GbEntryKind.smsCode ? _wrongCode : _mismatch,
            ),
          ),
          const SizedBox(height: AppSizes.s8),
        ],
        SimTarget(
          id: widget.targetId,
          child: GbPinPad(
            onDigit: _onDigit,
            onBack: _onBack,
            backLabel: ctx.t(_back),
          ),
        ),
      ],
    );
  }
}

/// Fingerprint login explanation: enabling is optional.
class FingerprintScene extends SceneSpec {
  const FingerprintScene();

  static const _title = LocalizedText(
    kk: 'Саусақ ізімен кіру',
    ru: 'Вход по отпечатку',
  );
  static const _body = LocalizedText(
    kk: 'Телефонның сенсорына саусағыңызды қойсаңыз, ПИН-сіз кіресіз. Бұл міндетті емес.',
    ru: 'Приложите палец к датчику телефона, и ПИН вводить не нужно. Это по желанию.',
  );
  static const _enable = LocalizedText(kk: 'Қосу', ru: 'Включить');
  static const _skip = LocalizedText(kk: 'Өткізу', ru: 'Пропустить');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    return GbPage(
      ctx: ctx,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Icon(Icons.fingerprint, color: t.primary, size: 48),
            ),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: Text(
                ctx.t(_title),
                style: AppTypography.label.copyWith(color: t.onSurface),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.s8),
        Text(
          ctx.t(_body),
          style: AppTypography.small.copyWith(color: t.onSurface),
        ),
        const SizedBox(height: AppSizes.s12),
        SimTarget(
          id: 'fp_enable',
          child: GbButton(
            label: ctx.t(_enable),
            icon: Icons.fingerprint,
            onTap: () =>
                ctx.report(const UserAction('fp_enable', GestureKind.tap)),
          ),
        ),
        const SizedBox(height: AppSizes.s8),
        SimTarget(
          id: 'fp_skip',
          child: GbButton(
            label: ctx.t(_skip),
            filled: false,
            onTap: () =>
                ctx.report(const UserAction('fp_skip', GestureKind.tap)),
          ),
        ),
      ],
    );
  }
}
