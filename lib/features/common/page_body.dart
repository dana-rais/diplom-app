import 'package:flutter/material.dart';

import 'package:kadam/core/theme/app_tokens.dart';

/// Standard scrolling page body: safe area, 16 dp padding, stretched column.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.topSafe = true});

  final List<Widget> children;
  final bool topSafe;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: topSafe,
    bottom: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
