import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

import '../widgets/scene_kit.dart';

class _Item {
  const _Item(this.id, this.name);

  final String id;
  final LocalizedText name;
}

const _items = [
  _Item('apple', LocalizedText(kk: 'Алма', ru: 'Яблоки')),
  _Item('bread', LocalizedText(kk: 'Нан', ru: 'Хлеб')),
  _Item('milk', LocalizedText(kk: 'Сүт', ru: 'Молоко')),
  _Item('cheese', LocalizedText(kk: 'Ірімшік', ru: 'Сыр')),
  _Item('tea', LocalizedText(kk: 'Шай', ru: 'Чай')),
  _Item('rice', LocalizedText(kk: 'Күріш', ru: 'Рис')),
  _Item('honey', LocalizedText(kk: 'Бал', ru: 'Мёд')),
  _Item('butter', LocalizedText(kk: 'Май', ru: 'Масло')),
  _Item('onion', LocalizedText(kk: 'Пияз', ru: 'Лук')),
  _Item('pear', LocalizedText(kk: 'Алмұрт', ru: 'Груши')),
  _Item('carrot', LocalizedText(kk: 'Сәбіз', ru: 'Морковь')),
  _Item('salt', LocalizedText(kk: 'Тұз', ru: 'Соль')),
];

/// A shopping list (id `list`) that does not fit the scene. When
/// [reportScroll] is set, a scroll that travelled at least [kSwipeDistance]
/// is reported as `scroll` (value `down` / `up`) on pointer-up (or when the
/// list stops, for assistive scrolling); otherwise scrolling only reports
/// `progress`. Items report `tap` on `item_<id>`; only `item_pear` is a target.
class ScrollListScene extends SceneSpec {
  const ScrollListScene({this.startScrolled = false, this.reportScroll = true});

  /// Start at the bottom of the list.
  final bool startScrolled;
  final bool reportScroll;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _ScrollList(spec: this, ctx: ctx);
}

class _ScrollList extends StatefulWidget {
  const _ScrollList({required this.spec, required this.ctx});

  final ScrollListScene spec;
  final SceneContext ctx;

  @override
  State<_ScrollList> createState() => _ScrollListState();
}

class _ScrollListState extends State<_ScrollList> {
  static const _rowHeight = 56.0;
  ScrollController _controller = ScrollController();
  bool _positioned = false;
  double _startOffset = 0;
  bool _pointerDown = false;
  bool _reported = false;

  /// Ignores the notifications of the initial layout / jump.
  bool _ready = false;

  static const _label = LocalizedText(
    kk: 'Азық-түлік тізімі',
    ru: 'Список продуктов',
  );

  SceneContext get ctx => widget.ctx;

  /// Reports the net scroll since the gesture started, once per gesture.
  void _finish() {
    if (_reported || !widget.spec.reportScroll || !_controller.hasClients) {
      return;
    }
    final delta = _controller.offset - _startOffset;
    if (delta.abs() < kSwipeDistance) return;
    _reported = true;
    ctx.report(
      UserAction('list', GestureKind.scroll, value: delta > 0 ? 'down' : 'up'),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ready = true;
      _startOffset = _controller.hasClients ? _controller.offset : 0;
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || !_ready) return false;
    if (n is ScrollStartNotification && !_pointerDown) {
      _startOffset = n.metrics.pixels;
      _reported = false;
    } else if (n is ScrollUpdateNotification) {
      ctx.report(const UserAction('list', GestureKind.progress));
    } else if (n is ScrollEndNotification) {
      _finish();
    }
    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = AppTypography.small.copyWith(
      color: t.onSurface,
      fontFamily: kFontFamily,
    );
    return Semantics(
      label: ctx.t(_label),
      container: true,
      child: Listener(
        onPointerDown: (_) {
          _pointerDown = true;
          _reported = false;
          _startOffset = _controller.hasClients ? _controller.offset : 0;
        },
        onPointerUp: (_) {
          _pointerDown = false;
          _finish();
        },
        onPointerCancel: (_) => _pointerDown = false,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: LayoutBuilder(
            builder: (context, box) {
              if (!_positioned) {
                // Start exactly at the bottom: an out-of-range offset would
                // make the list animate back (and report scrolling).
                _positioned = true;
                if (widget.spec.startScrolled) {
                  _controller.dispose();
                  _controller = ScrollController(
                    initialScrollOffset: math.max(
                      0,
                      _items.length * _rowHeight - box.maxHeight,
                    ),
                  );
                }
              }
              return SimTarget(
                key: const ValueKey('list'),
                id: 'list',
                child: ListView(
                  controller: _controller,
                  itemExtent: _rowHeight,
                  children: [
                    for (final item in _items)
                      _row(item, style, t, item.id == 'pear'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(_Item item, TextStyle style, AppTokens t, bool target) {
    final row = InkWell(
      key: ValueKey('row_${item.id}'),
      onTap: () => ctx.report(UserAction('item_${item.id}', GestureKind.tap)),
      child: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.cardBorder)),
        ),
        child: Text(ctx.t(item.name), style: style),
      ),
    );
    return target
        ? SimTarget(
            key: const ValueKey('item_pear'),
            id: 'item_pear',
            child: row,
          )
        : row;
  }
}
