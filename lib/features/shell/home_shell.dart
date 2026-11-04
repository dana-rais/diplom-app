import 'package:flutter/material.dart';

import '../common/app_bottom_nav.dart';
import '../home/home_screen.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_screen.dart';

/// Home / Progress / Settings tabs behind [AppBottomNav]. Tabs keep their
/// scroll position (IndexedStack).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: const [HomeScreen(), ProgressScreen(), SettingsScreen()],
    ),
    bottomNavigationBar: AppBottomNav(
      currentIndex: _index,
      onSelected: (i) => setState(() => _index = i),
    ),
  );
}
