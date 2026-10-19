import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';

import '../widgets/scene_kit.dart';

/// Which thing is carried to the bin.
enum DragItem { photo, letter, file }

class _ItemInfo {
  const _ItemInfo(this.icon, this.name);

  final IconData icon;
  final LocalizedText name;
}

const _itemInfo = {
  DragItem.photo: _ItemInfo(Icons.photo, LocalizedText(kk: 'Фото', ru: 'Фото')),
  DragItem.letter: _ItemInfo(
    Icons.mail,
    LocalizedText(kk: 'Хат', ru: 'Письмо'),
  ),
  DragItem.file: _ItemInfo(
    Icons.description,
    LocalizedText(kk: 'Файл', ru: 'Файл'),
  ),
};

/// Drag an item (id `item`) into the bin (`bin`). Drag start reports
/// `progress`. On pointer-up the scene reports `drag` on `item` with the value
/// `bin` (dropped on the bin), `box` (dropped on the decoy folder) or `none`
/// (dropped elsewhere). With [decoy] a folder is shown next to the bin; with
/// [binFirst] the bin is on the left / top.
class DragToBinScene extends SceneSpec {
  const DragToBinScene({
    this.item = DragItem.photo,
    this.decoy = false,
    this.binFirst = false,
  });

  final DragItem item;
  final bool decoy;
  final bool binFirst;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _DragToBin(spec: this, ctx: ctx);
}

class _DragToBin extends StatefulWidget {
  const _DragToBin({required this.spec, required this.ctx});

  final DragToBinScene spec;
  final SceneContext ctx;

  @override
  State<_DragToBin> createState() => _DragToBinState();
}

class _DragToBinState extends State<_DragToBin> {
  bool _binned = false;

  static const _binName = LocalizedText(kk: 'Себет', ru: 'Корзина');
  static const _boxName = LocalizedText(kk: 'Қалта', ru: 'Папка');
  static const _moveAction = LocalizedText(
    kk: 'Себетке жылжыту',
    ru: 'Перенести в корзину',
  );
  static const _done = LocalizedText(kk: 'Себетте', ru: 'В корзине');

  SceneContext get ctx => widget.ctx;

  void _report(String value) =>
      ctx.report(UserAction('item', GestureKind.drag, value: value));

  Widget _itemTile(BuildContext context, {double opacity = 1}) {
    final t = context.tokens;
    final info = _itemInfo[widget.spec.item]!;
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: t.primary,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        ),
        child: Icon(info.icon, size: 40, color: t.onPrimary),
      ),
    );
  }

  Widget _item(BuildContext context) {
    final info = _itemInfo[widget.spec.item]!;
    return SimTarget(
      key: const ValueKey('item'),
      id: 'item',
      child: Semantics(
        label: ctx.t(info.name),
        customSemanticsActions: {
          CustomSemanticsAction(label: ctx.t(_moveAction)): () {
            setState(() => _binned = true);
            _report('bin');
          },
        },
        excludeSemantics: true,
        child: Draggable<String>(
          data: 'item',
          onDragStarted: () =>
              ctx.report(const UserAction('item', GestureKind.progress)),
          onDraggableCanceled: (_, _) => _report('none'),
          feedback: Material(
            type: MaterialType.transparency,
            child: _itemTile(context),
          ),
          childWhenDragging: _itemTile(context, opacity: 0.3),
          child: _itemTile(context),
        ),
      ),
    );
  }

  /// What stays where the item was after it went into the bin.
  Widget _placed(BuildContext context) => Semantics(
    label: ctx.t(_done),
    child: SizedBox(
      width: 72,
      height: 72,
      child: Icon(Icons.check_circle, size: 48, color: context.tokens.success),
    ),
  );

  Widget _drop(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onDrop,
  }) {
    final t = context.tokens;
    return DragTarget<String>(
      onAcceptWithDetails: (_) => onDrop(),
      builder: (context, candidate, _) {
        final hot = candidate.isNotEmpty;
        return Container(
          key: key,
          constraints: const BoxConstraints(minWidth: 112, minHeight: 88),
          padding: const EdgeInsets.all(AppSizes.s8),
          decoration: BoxDecoration(
            color: hot ? t.primaryContainer : t.card,
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
            border: Border.all(color: t.primary, width: hot ? 4 : 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: t.primary),
              SceneCaption(label),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final bin = SimTarget(
      key: const ValueKey('bin'),
      id: 'bin',
      child: _drop(
        context,
        key: const ValueKey('bin_zone'),
        icon: Icons.delete,
        label: ctx.t(_binName),
        onDrop: () {
          setState(() => _binned = true);
          _report('bin');
        },
      ),
    );
    final box = spec.decoy
        ? _drop(
            context,
            key: const ValueKey('box'),
            icon: Icons.folder,
            label: ctx.t(_boxName),
            onDrop: () => _report('box'),
          )
        : null;
    final item = _binned ? _placed(context) : _item(context);
    final targets = [
      if (spec.binFirst) ...[bin, ?box] else ...[?box, bin],
    ];
    if (spec.decoy) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 72, child: Center(child: item)),
            const SizedBox(height: AppSizes.s12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSizes.gap,
              runSpacing: AppSizes.gap,
              children: targets,
            ),
          ],
        ),
      );
    }
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (spec.binFirst) ...[bin, const SizedBox(width: 48), item],
          if (!spec.binFirst) ...[item, const SizedBox(width: 48), bin],
        ],
      ),
    );
  }
}
