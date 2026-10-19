import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

/// A document with deliberately small text.
enum PinchDocument { receipt, recipe }

class _DocText {
  const _DocText(this.label, this.title, this.lines);

  final LocalizedText label;
  final LocalizedText title;
  final List<LocalizedText> lines;
}

const _docs = {
  PinchDocument.receipt: _DocText(
    LocalizedText(kk: 'Түбіртек', ru: 'Квитанция'),
    LocalizedText(kk: 'Түбіртек (оқу)', ru: 'Квитанция (учебная)'),
    [
      LocalizedText(
        kk: 'Жарық · ЭнергоСбыт-Демо',
        ru: 'Свет · ЭнергоСбыт-Демо',
      ),
      LocalizedText(
        kk: 'Жеке шот: 000 123 456',
        ru: 'Лицевой счёт: 000 123 456',
      ),
      LocalizedText(kk: 'Төлем сомасы: 4 520 ₸', ru: 'Сумма к оплате: 4 520 ₸'),
      LocalizedText(
        kk: 'Төлеу мерзімі: 25-іне дейін',
        ru: 'Срок оплаты: до 25 числа',
      ),
    ],
  ),
  PinchDocument.recipe: _DocText(
    LocalizedText(kk: 'Рецепт', ru: 'Рецепт'),
    LocalizedText(kk: 'Палау (оқу рецепті)', ru: 'Плов (учебный рецепт)'),
    [
      LocalizedText(kk: 'Күріш — 2 стақан', ru: 'Рис — 2 стакана'),
      LocalizedText(kk: 'Сәбіз — 3 дана', ru: 'Морковь — 3 штуки'),
      LocalizedText(kk: 'Ет — 500 г', ru: 'Мясо — 500 г'),
      LocalizedText(kk: '40 минут қайнатыңыз', ru: 'Варить 40 минут'),
    ],
  ),
};

/// A small-print document (id `receipt`) in an [InteractiveViewer]. Putting a
/// second finger down reports `progress`; when the last finger is lifted after
/// a two-finger gesture, `pinchZoom` is reported with value `in` (scale >= 2),
/// `out` (scale <= 1.1) or `part` (in between).
class PinchDocScene extends SceneSpec {
  const PinchDocScene({
    this.document = PinchDocument.receipt,
    this.startZoomed = false,
  });

  final PinchDocument document;
  final bool startZoomed;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _PinchDoc(spec: this, ctx: ctx);
}

class _PinchDoc extends StatefulWidget {
  const _PinchDoc({required this.spec, required this.ctx});

  final PinchDocScene spec;
  final SceneContext ctx;

  @override
  State<_PinchDoc> createState() => _PinchDocState();
}

class _PinchDocState extends State<_PinchDoc> {
  static const _zoomedStart = 2.5;
  late final TransformationController _controller = TransformationController(
    widget.spec.startZoomed
        ? (Matrix4.identity()..scaleByDouble(_zoomedStart, _zoomedStart, 1, 1))
        : null,
  );
  final Set<int> _pointers = {};
  bool _multi = false;

  SceneContext get ctx => widget.ctx;

  void _reportScale() {
    final s = _controller.value.getMaxScaleOnAxis();
    final value = s >= 2 ? 'in' : (s <= 1.1 ? 'out' : 'part');
    ctx.report(UserAction('receipt', GestureKind.pinchZoom, value: value));
  }

  void _semantic(double scale) {
    _controller.value = Matrix4.identity()..scaleByDouble(scale, scale, 1, 1);
    _reportScale();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final doc = _docs[widget.spec.document]!;
    final style = AppTypography.small.copyWith(
      color: t.onSurface,
      fontFamily: kFontFamily,
    );
    // The document is a picture: laid out on a fixed 420x300 canvas at 18 sp
    // and scaled down to fit, so it looks small until the user zooms in.
    final canvas = Container(
      width: 420,
      height: 300,
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: t.card,
        border: Border.all(color: t.primary, width: 3),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ctx.t(doc.title),
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSizes.s12),
            for (final line in doc.lines) ...[
              Text(ctx.t(line), style: style),
              const SizedBox(height: AppSizes.s8),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      label: ctx.t(doc.label),
      onIncrease: () => _semantic(2.5),
      onDecrease: () => _semantic(1),
      excludeSemantics: true,
      child: SimTarget(
        key: const ValueKey('receipt'),
        id: 'receipt',
        child: Listener(
          onPointerDown: (e) {
            _pointers.add(e.pointer);
            if (_pointers.length >= 2 && !_multi) {
              _multi = true;
              ctx.report(const UserAction('receipt', GestureKind.progress));
            }
          },
          onPointerUp: (e) {
            _pointers.remove(e.pointer);
            if (_pointers.isEmpty && _multi) {
              _multi = false;
              _reportScale();
            }
          },
          onPointerCancel: (e) {
            _pointers.remove(e.pointer);
            if (_pointers.isEmpty) _multi = false;
          },
          child: ClipRect(
            child: InteractiveViewer(
              key: const ValueKey('viewer'),
              transformationController: _controller,
              minScale: 1,
              maxScale: 4,
              child: Center(child: FittedBox(child: canvas)),
            ),
          ),
        ),
      ),
    );
  }
}
