import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,

      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.route_outlined),
          label: 'Roadmap',
        ),
        NavigationDestination(
          icon: Icon(Icons.psychology_outlined),
          label: 'Skills',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          label: 'Progress',
        ),
      ],
    );
  }
}