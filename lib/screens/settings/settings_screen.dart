import 'package:flutter/material.dart';

import 'sections/ai_settings_section.dart';
import 'sections/data_settings_section.dart';
import 'sections/profile_settings_section.dart';
import 'sections/roadmap_settings_section.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final String? initialSection;

  const SettingsScreen({
    super.key,
    required this.onThemeToggle,
    this.initialSection,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _selectedSection;

  @override
  void initState() {
    super.initState();
    _selectedSection = widget.initialSection;
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSection != null &&
        widget.initialSection != oldWidget.initialSection) {
      _selectedSection = widget.initialSection;
    }
  }

  void _openSection(String section) {
    setState(() => _selectedSection = section);
  }

  void _goBack() {
    setState(() => _selectedSection = null);
  }

  Widget _buildSection() {
    switch (_selectedSection) {
      case 'profile':
        return ProfileSettingsSection(onThemeToggle: widget.onThemeToggle);
      case 'ai':
        return const AISettingsSection();
      case 'roadmap':
        return const RoadmapSettingsSection();
      case 'data':
        return const DataSettingsSection();
      default:
        return const SizedBox.shrink();
    }
  }

  String get _sectionTitle {
    switch (_selectedSection) {
      case 'profile':
        return 'Student Profile';
      case 'ai':
        return 'Local AI Configuration';
      case 'roadmap':
        return 'Roadmap Management';
      case 'data':
        return 'Data Management';
      default:
        return 'Settings';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selectedSection != null) ...[
                Row(
                  children: [
                    IconButton(
                      onPressed: _goBack,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _sectionTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSection(),
              ] else ...[
                Text(
                  'Settings',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Manage your profile, local AI server, roadmap, theme, and local data.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                _settingsCard(
                  icon: Icons.person_outline,
                  title: 'Student Profile',
                  subtitle: 'View and edit your complete personal, academic, and career profile.',
                  onTap: () => _openSection('profile'),
                ),
                _settingsCard(
                  icon: Icons.smart_toy_outlined,
                  title: 'Local AI Configuration',
                  subtitle: 'Edit LM Studio URL & model, test connection, and view network tips.',
                  onTap: () => _openSection('ai'),
                ),
                _settingsCard(
                  icon: Icons.route_outlined,
                  title: 'Roadmap Management',
                  subtitle: 'View stats, reset progress, restore defaults, or clear roadmap.',
                  onTap: () => _openSection('roadmap'),
                ),
                _settingsCard(
                  icon: Icons.storage_outlined,
                  title: 'Data Management',
                  subtitle: 'Manage locally stored profile, skills, tasks, study plans, and chats.',
                  onTap: () => _openSection('data'),
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.all(16),
                    secondary: CircleAvatar(
                      child: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                    ),
                    title: const Text(
                      'Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isDark ? 'Dark theme enabled' : 'Light theme enabled',
                    ),
                    value: isDark,
                    onChanged: (_) => widget.onThemeToggle(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
