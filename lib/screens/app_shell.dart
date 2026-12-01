import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/common/brew_bottom_nav.dart';

/// Hosts the five primary sections with a fixed bottom navigation bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BrewBottomNav(
        currentIndex: navigationShell.currentIndex,
        // Tapping the active tab again returns to that tab's root page.
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
