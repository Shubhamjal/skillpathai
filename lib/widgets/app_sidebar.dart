import 'package:flutter/material.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const List<String> items = [
    'Overview',
    'My Roadmap',
    'My Skills',
    'Progress',
    'Settings',
  ];

  static const List<IconData> icons = [
    Icons.dashboard_outlined,
    Icons.route_outlined,
    Icons.psychology_outlined,
    Icons.insights_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'SkillPathAI',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Divider(),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final selected = selectedIndex == index;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: ListTile(
                    selected: selected,
                    selectedTileColor:
                    Theme.of(context).colorScheme.primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: Icon(icons[index]),
                    title: Text(items[index]),
                    onTap: () => onSelected(index),
                  ),
                );
              },
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'SIC 2026 • SkillPathAI',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}