import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';

import '../widgets/gb_widgets.dart';

/// One tappable row of a [MenuScene]. Tapping reports `tap` on [id]
/// (a wrong row is simply a miss for the engine).
class GbItem {
  const GbItem(this.id, this.title, this.icon, {this.subtitle});

  final String id;
  final LocalizedText title;
  final LocalizedText? subtitle;
  final IconData icon;
}

/// A screen with a list of big rows: bank home, menus, search results.
class MenuScene extends SceneSpec {
  const MenuScene({
    required this.brand,
    required this.items,
    this.title,
    this.balanceLabel,
    this.balance,
  });

  final GbBrand brand;
  final LocalizedText? title;
  final List<GbItem> items;

  /// Optional account card on top of the bank home screen.
  final LocalizedText? balanceLabel;
  final String? balance;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    return GbPage(
      ctx: ctx,
      brand: brand,
      title: title,
      children: [
        if (balance != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s8),
            child: GbCard(
              child: Semantics(
                container: true,
                label: '${ctx.t(balanceLabel!)}: $balance',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ctx.t(balanceLabel!),
                      style: AppTypography.small.copyWith(color: t.onSurface2),
                    ),
                    Text(
                      balance!,
                      style: AppTypography.title.copyWith(color: t.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ),
        for (final item in items) ...[
          SimTarget(
            id: item.id,
            child: GbTile(
              title: ctx.t(item.title),
              subtitle: item.subtitle == null ? null : ctx.t(item.subtitle!),
              icon: item.icon,
              onTap: () => ctx.report(UserAction(item.id, GestureKind.tap)),
            ),
          ),
          const SizedBox(height: AppSizes.s8),
        ],
      ],
    );
  }
}

/// An input screen. Without [buttonId] the field is empty and a suggestion
/// chip ([chipId]) fills it; with [buttonId] the field is filled and the big
/// button continues.
class FieldScene extends SceneSpec {
  const FieldScene({
    required this.brand,
    required this.title,
    required this.fieldLabel,
    required this.placeholder,
    required this.value,
    this.caption,
    this.chipId,
    this.buttonId,
    this.buttonLabel,
  }) : assert((chipId == null) != (buttonId == null)),
       assert(buttonId == null || buttonLabel != null);

  final GbBrand brand;
  final LocalizedText title;
  final LocalizedText? caption;
  final LocalizedText fieldLabel;
  final LocalizedText placeholder;
  final LocalizedText value;
  final String? chipId;
  final String? buttonId;
  final LocalizedText? buttonLabel;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    final filled = buttonId != null;
    return GbPage(
      ctx: ctx,
      brand: brand,
      title: title,
      children: [
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.s8),
            child: Text(
              ctx.t(caption!),
              style: AppTypography.small.copyWith(color: t.onSurface2),
            ),
          ),
        Text(
          ctx.t(fieldLabel),
          style: AppTypography.small.copyWith(color: t.onSurface2),
        ),
        const SizedBox(height: AppSizes.s4),
        Semantics(
          container: true,
          label:
              '${ctx.t(fieldLabel)}: '
              '${ctx.t(filled ? value : placeholder)}',
          excludeSemantics: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
              border: Border.all(
                color: filled ? t.primary : t.cardBorder,
                width: AppSizes.outline,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tapMain),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    ctx.t(filled ? value : placeholder),
                    style: AppTypography.body.copyWith(
                      color: filled ? t.onSurface : t.onSurface2,
                      fontWeight: filled ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s12),
        if (filled)
          SimTarget(
            id: buttonId!,
            child: GbButton(
              label: ctx.t(buttonLabel!),
              onTap: () => ctx.report(UserAction(buttonId!, GestureKind.tap)),
            ),
          )
        else
          SimTarget(
            id: chipId!,
            child: GbTile(
              title: ctx.t(value),
              icon: Icons.touch_app,
              onTap: () => ctx.report(UserAction(chipId!, GestureKind.tap)),
            ),
          ),
      ],
    );
  }
}

/// A label/value line, optionally carrying a numbered marker.
class GbRow {
  const GbRow(this.label, this.value, {this.marker});

  final LocalizedText label;
  final LocalizedText value;
  final int? marker;
}

Widget _rows(BuildContext context, SceneContext ctx, List<GbRow> rows) {
  final t = context.tokens;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.s8),
          child: Semantics(
            container: true,
            label:
                '${r.marker == null ? '' : '${r.marker}. '}'
                '${ctx.t(r.label)}: ${ctx.t(r.value)}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.marker != null) ...[
                  GbMarker(r.marker!),
                  const SizedBox(width: AppSizes.s8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ctx.t(r.label),
                        style: AppTypography.small.copyWith(
                          color: t.onSurface2,
                        ),
                      ),
                      Text(
                        ctx.t(r.value),
                        style: AppTypography.label.copyWith(color: t.onSurface),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// The emphasised «check before you pay / send» screen: numbered markers on
/// the facts to verify, a big confirm button and a quiet «Изменить».
class ConfirmScene extends SceneSpec {
  const ConfirmScene({
    required this.brand,
    required this.title,
    required this.rows,
    required this.note,
    required this.actionId,
    required this.actionLabel,
    required this.editId,
    required this.editLabel,
  });

  final GbBrand brand;
  final LocalizedText title;
  final List<GbRow> rows;
  final LocalizedText note;
  final String actionId;
  final LocalizedText actionLabel;
  final String editId;
  final LocalizedText editLabel;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    return GbPage(
      ctx: ctx,
      brand: brand,
      children: [
        GbCard(
          emphasis: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ctx.t(title),
                style: AppTypography.label.copyWith(color: t.onSurface),
              ),
              const SizedBox(height: AppSizes.s8),
              _rows(context, ctx, rows),
              Text(
                ctx.t(note),
                style: AppTypography.small.copyWith(color: t.onSurface2),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s12),
        SimTarget(
          id: actionId,
          child: GbButton(
            label: ctx.t(actionLabel),
            onTap: () => ctx.report(UserAction(actionId, GestureKind.tap)),
          ),
        ),
        const SizedBox(height: AppSizes.s8),
        SimTarget(
          id: editId,
          child: GbButton(
            label: ctx.t(editLabel),
            filled: false,
            onTap: () => ctx.report(UserAction(editId, GestureKind.tap)),
          ),
        ),
      ],
    );
  }
}

/// Outcome / information screen: receipt, order steps, status, certificate.
class ResultScene extends SceneSpec {
  const ResultScene({
    required this.brand,
    required this.title,
    required this.icon,
    required this.rows,
    required this.buttonId,
    required this.buttonLabel,
    this.stamp,
  });

  final GbBrand brand;
  final LocalizedText title;
  final IconData icon;
  final List<GbRow> rows;

  /// «ОБРАЗЕЦ» line on the training certificate.
  final LocalizedText? stamp;
  final String buttonId;
  final LocalizedText buttonLabel;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    return GbPage(
      ctx: ctx,
      brand: brand,
      children: [
        GbCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(icon, color: t.success, size: AppSizes.icon),
                  ),
                  const SizedBox(width: AppSizes.s8),
                  Expanded(
                    child: Text(
                      ctx.t(title),
                      style: AppTypography.label.copyWith(color: t.success),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s8),
              _rows(context, ctx, rows),
              if (stamp != null)
                Text(
                  ctx.t(stamp!),
                  style: AppTypography.small.copyWith(
                    color: t.onSurface2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s12),
        SimTarget(
          id: buttonId,
          child: GbButton(
            label: ctx.t(buttonLabel),
            onTap: () => ctx.report(UserAction(buttonId, GestureKind.tap)),
          ),
        ),
      ],
    );
  }
}
