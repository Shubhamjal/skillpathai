import 'package:flutter/material.dart';

import '../screens/ai/ai_assistant_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/progress/progress_screen.dart';
import '../screens/roadmap/roadmap_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/skills/skills_screen.dart';
import '../screens/tasks/tasks_screen.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/app_top_bar.dart';

class AppShell extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const AppShell({super.key, required this.onThemeToggle});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // 0 Dashboard | 1 Roadmap | 2 Tasks | 3 Planner | 4 AI Assistant
  // 5 Skills    | 6 Progress | 7 Settings
  int _selectedIndex = 0;
  String? _settingsInitialSection;

  static const List<String> _titles = [
    'Overview',
    'My Roadmap',
    'Tasks',
    'Study Planner',
    'AI Assistant',
    'My Skills',
    'Progress',
    'Settings',
  ];

  void _navigate(int index) {
    setState(() {
      _selectedIndex = index;
      if (index != 7) {
        _settingsInitialSection = null;
      }
    });
  }

  void _openAISettings() {
    setState(() {
      _settingsInitialSection = 'ai';
      _selectedIndex = 7;
    });
  }

  /// Maps full navigation index to the 5 mobile bottom nav items:
  /// 0 Home | 1 Roadmap | 2 Tasks | 3 AI | 4 Skills.
  int get _mobileNavIndex {
    switch (_selectedIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 2;
      case 4:
        return 3;
      case 5:
        return 4;
      default:
        return 0;
    }
  }

  void _onMobileNavSelected(int navIndex) {
    const mapping = [0, 1, 2, 4, 5];
    _navigate(mapping[navIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;
    final isTablet = width >= 650 && width < 1000;

    final screens = <Widget>[
      DashboardScreen(onNavigate: _navigate),
      const RoadmapScreen(),
      const TasksScreen(),
      const CalendarScreen(),
      AIAssistantScreen(embedded: true, onOpenAISettings: _openAISettings),
      const SkillsScreen(),
      const ProgressScreen(),
      SettingsScreen(
        onThemeToggle: widget.onThemeToggle,
        initialSection: _settingsInitialSection,
      ),
    ];

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop)
            AppSidebar(selectedIndex: _selectedIndex, onSelected: _navigate),
          if (isTablet)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _navigate,
              labelType: NavigationRailLabelType.selected,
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
                  icon: Icon(Icons.task_alt_outlined),
                  label: Text('Tasks'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: Text('Planner'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  label: Text('AI'),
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
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppTopBar(
                    title: _titles[_selectedIndex],
                    onThemeToggle: widget.onThemeToggle,
                    onPlannerPressed: () => _navigate(3),
                    onProgressPressed: () => _navigate(6),
                    onSettingsPressed: () => _navigate(7),
                  ),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: screens,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !isDesktop && !isTablet
          ? AppBottomNavigation(
              selectedIndex: _mobileNavIndex,
              onSelected: _onMobileNavSelected,
            )
          : null,
    );
  }
}
