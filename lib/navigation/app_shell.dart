import 'package:flutter/material.dart';

import '../screens/dashboard/dashboard_screen.dart';
import '../screens/roadmap/roadmap_screen.dart';
import '../screens/skills/skills_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/settings/settings_screen.dart';

import '../widgets/app_sidebar.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/app_bottom_navigation.dart';

class AppShell extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const AppShell({
    super.key,
    required this.onThemeToggle,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    DashboardScreen(),
    RoadmapScreen(),
    SkillsScreen(),
    ProgressScreen(),
    SettingsScreen(),
  ];

  final List<String> titles = [
    'Overview',
    'My Roadmap',
    'My Skills',
    'Progress',
    'Settings',
  ];

  void _navigate(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isDesktop = width >= 900;
    final isTablet = width >= 600 && width < 900;

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop)
            AppSidebar(
              selectedIndex: selectedIndex,
              onSelected: _navigate,
            ),

          if (isTablet)
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: _navigate,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.route_outlined),
                  label: Text('Roadmap'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.psychology_outlined),
                  label: Text('Skills'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.insights_outlined),
                  label: Text('Progress'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: Text('Settings'),
                ),
              ],
            ),

          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  title: titles[selectedIndex],
                  onThemeToggle: widget.onThemeToggle,
                  onSettingsPressed: () => _navigate(4),
                ),

                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: !isDesktop && !isTablet
          ? AppBottomNavigation(
        selectedIndex: selectedIndex,
        onSelected: _navigate,
      )
          : null,
    );
  }
}