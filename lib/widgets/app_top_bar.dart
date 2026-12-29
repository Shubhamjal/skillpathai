import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onThemeToggle;
  final VoidCallback? onSettingsPressed;

  const AppTopBar({
    super.key,
    required this.title,
    required this.onThemeToggle,
    this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Settings
          IconButton(
            tooltip: 'Settings',
            onPressed: onSettingsPressed,
            icon: const Icon(Icons.settings_outlined),
          ),

          // Theme toggle
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: onThemeToggle,
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
            ),
          ),

          const SizedBox(width: 8),

          const CircleAvatar(
            child: Text('S'),
          ),
        ],
      ),
    );
  }
}