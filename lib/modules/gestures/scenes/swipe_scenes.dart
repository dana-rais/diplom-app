import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

import '../widgets/scene_kit.dart';
import '../widgets/swipe_detector.dart';

const _photoIcons = [Icons.local_florist, Icons.landscape, Icons.pets];

const _photoNames = [
  LocalizedText(kk: 'Гүлдер', ru: 'Цветы'),
  LocalizedText(kk: 'Пейзаж', ru: 'Пейзаж'),
  LocalizedText(kk: 'Мысық', ru: 'Кошка'),
];

/// A photo pager (id `pager`). A swipe left/right reports `swipeLeft` /
/// `swipeRight` on pointer-up and turns the page; a short touch reports `tap`.
class SwipePagerScene extends SceneSpec {
  const SwipePagerScene({this.startPage = 0});

  final int startPage;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _SwipePager(spec: this, ctx: ctx);
}

class _SwipePager extends StatefulWidget {
  const _SwipePager({required this.spec, required this.ctx});

  final SwipePagerScene spec;
  final SceneContext ctx;

  @override
  State<_SwipePager> createState() => _SwipePagerState();
}

class _SwipePagerState extends State<_SwipePager> {
  late int _page = widget.spec.startPage;
  double _dx = 0;

  SceneContext get ctx => widget.ctx;

  void _swipe(GestureKind kind) {
    setState(() {
      if (kind == GestureKind.swipeLeft && _page < _photoIcons.length - 1) {
        _page++;
      } else if (kind == GestureKind.swipeRight && _page > 0) {
        _page--;
      }
    });
    ctx.report(UserAction('pager', kind));
  }

  @override
  Widget build(BuildContext context) {
    final label =
        '${ctx.t(const LocalizedText(kk: 'Фото', ru: 'Фото'))} '
        '${_page + 1} / ${_photoIcons.length}';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SimTarget(
            key: const ValueKey('pager'),
            id: 'pager',
            child: Semantics(
              label: '$label, ${ctx.t(_photoNames[_page])}',
              onScrollLeft: () => _swipe(GestureKind.swipeLeft),
              onScrollRight: () => _swipe(GestureKind.swipeRight),
              excludeSemantics: true,
              child: SwipeDetector(
                onStart: () =>
                    ctx.report(const UserAction('pager', GestureKind.progress)),
                onMove: (total) => setState(() => _dx = total.dx),
                onSwipe: _swipe,
                onShort: () =>
                    ctx.report(const UserAction('pager', GestureKind.tap)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Transform.translate(
                    offset: Offset(_dx.clamp(-60.0, 60.0), 0),
                    child: PhotoTile(
                      icon: _photoIcons[_page],
                      width: 180,
                      height: 110,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SceneCaption('$label · ${ctx.t(_photoNames[_page])}'),
        ],
      ),
    );
  }
}

/// A notification card (id `notification`) to swipe away. Any horizontal swipe
/// reports `swipeLeft` / `swipeRight` and removes the card; a short touch
/// reports `tap` and the card stays.
class SwipeDismissScene extends SceneSpec {
  const SwipeDismissScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _SwipeDismiss(ctx: ctx);
}

class _SwipeDismiss extends StatefulWidget {
  const _SwipeDismiss({required this.ctx});

  final SceneContext ctx;

  @override
  State<_SwipeDismiss> createState() => _SwipeDismissState();
}

class _SwipeDismissState extends State<_SwipeDismiss> {
  bool _gone = false;
  double _dx = 0;

  static const _title = LocalizedText(kk: 'Хабар', ru: 'Хабар');
  static const _body = LocalizedText(
    kk: 'Жаңа хабарлама',
    ru: 'Новое сообщение',
  );
  static const _done = LocalizedText(
    kk: 'Дайын. Хабарландыру жоқ',
    ru: 'Готово. Уведомлений нет',
  );

  SceneContext get ctx => widget.ctx;

  void _swipe(GestureKind kind) {
    setState(() => _gone = true);
    ctx.report(UserAction('notification', kind));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (_gone) return Center(child: SceneCaption(ctx.t(_done), bold: true));
    final style = AppTypography.small.copyWith(
      color: t.onSurface,
      fontFamily: kFontFamily,
    );
    return Center(
      child: SimTarget(
        key: const ValueKey('notification'),
        id: 'notification',
        child: Semantics(
          label: '${ctx.t(_title)}. ${ctx.t(_body)}',
          onScrollLeft: () => _swipe(GestureKind.swipeLeft),
          onScrollRight: () => _swipe(GestureKind.swipeRight),
          excludeSemantics: true,
          child: SwipeDetector(
            onStart: () => ctx.report(
              const UserAction('notification', GestureKind.progress),
            ),
            onMove: (total) => setState(() => _dx = total.dx),
            onSwipe: _swipe,
            onShort: () =>
                ctx.report(const UserAction('notification', GestureKind.tap)),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s8),
              child: Transform.translate(
                offset: Offset(_dx, 0),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.all(AppSizes.s12),
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                    border: Border.all(color: t.primary, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications, color: t.primary, size: 32),
                      const SizedBox(width: AppSizes.s8),
                      Flexible(
                        child: Text(
                          '${ctx.t(_title)}\n${ctx.t(_body)}',
                          style: style,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
