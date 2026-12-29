import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onThemeToggle;
  final VoidCallback? onPlannerPressed;
  final VoidCallback? onProgressPressed;
  final VoidCallback? onSettingsPressed;

  const AppTopBar({
    super.key,
    required this.title,
    required this.onThemeToggle,
    this.onPlannerPressed,
    this.onProgressPressed,
    this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = context.watch<AppProvider>().studentProfile?.name.trim() ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (onPlannerPressed != null)
            IconButton(
              tooltip: 'Study Planner',
              onPressed: onPlannerPressed,
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          if (onProgressPressed != null)
            IconButton(
              tooltip: 'Progress',
              onPressed: onProgressPressed,
              icon: const Icon(Icons.insights_outlined),
            ),
          IconButton(
            tooltip: 'Settings',
            onPressed: onSettingsPressed,
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: onThemeToggle,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: 6),
          CircleAvatar(
            radius: 17,
            child: Text(
              initial,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
