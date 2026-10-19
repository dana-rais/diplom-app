import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/sim_api/target_registry.dart';
import 'package:kadam/core/theme/app_tokens.dart';

import '../widgets/scene_kit.dart';

/// One filled circle to tap ([targetSize] dp, id `circle`) and optional
/// outlined look-alikes ([decoySize] dp, ids `decoy_1`, `decoy_2`) that
/// report their own id on tap. [targetIndex] is the circle's position.
class TapCirclesScene extends SceneSpec {
  const TapCirclesScene({
    required this.targetSize,
    this.decoys = 0,
    this.decoySize = 64,
    this.targetIndex = 0,
  });

  final double targetSize;
  final int decoys;
  final double decoySize;
  final int targetIndex;

  static const _targetLabel = LocalizedText(
    kk: 'Боялған шеңбер',
    ru: 'Закрашенный круг',
  );
  static const _decoyLabel = LocalizedText(kk: 'Бос шеңбер', ru: 'Пустой круг');

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    Widget circle({
      required Key key,
      required String id,
      required double size,
      required bool decoy,
    }) {
      void onTap() => ctx.report(UserAction(id, GestureKind.tap));
      return Semantics(
        button: true,
        label: ctx.t(decoy ? _decoyLabel : _targetLabel),
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            key: key,
            width: size,
            height: size,
            decoration: circleDecoration(t, decoy: decoy),
          ),
        ),
      );
    }

    final children = <Widget>[];
    var decoyNo = 0;
    for (var i = 0; i <= decoys; i++) {
      if (i == targetIndex) {
        children.add(
          SimTarget(
            key: const ValueKey('circle'),
            id: 'circle',
            shape: TargetShape.circle,
            child: circle(
              key: const ValueKey('circle_shape'),
              id: 'circle',
              size: targetSize,
              decoy: false,
            ),
          ),
        );
      } else {
        decoyNo++;
        children.add(
          circle(
            key: ValueKey('decoy_$decoyNo'),
            id: 'decoy_$decoyNo',
            size: decoySize,
            decoy: true,
          ),
        );
      }
    }
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSizes.gap,
        runSpacing: AppSizes.gap,
        children: children,
      ),
    );
  }
}
