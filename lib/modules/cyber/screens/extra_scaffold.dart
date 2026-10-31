import 'package:flutter/material.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';
import 'package:kadam/core/widgets/labeled_back_button.dart';

/// Full screen used by the cyber extras: back button, title, scrolling body.
class CyberExtraScaffold extends StatelessWidget {
  const CyberExtraScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.s16,
                AppSizes.s12,
                AppSizes.s16,
                AppSizes.s8,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: LabeledBackButton(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.s16,
                  AppSizes.s8,
                  AppSizes.s16,
                  AppSizes.s24,
                ),
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTypography.title.copyWith(color: t.onSurface),
                    ),
                  ),
                  const SizedBox(height: AppSizes.s16),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
