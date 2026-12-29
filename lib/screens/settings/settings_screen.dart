import 'package:flutter/material.dart';

import 'sections/ai_settings_section.dart';
import 'sections/data_settings_section.dart';
import 'sections/profile_settings_section.dart';
import 'sections/roadmap_settings_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _selectedSection;

  void _openSection(String section) {
    setState(() {
      _selectedSection = section;
    });
  }

  void _goBack() {
    setState(() {
      _selectedSection = null;
    });
  }

  Widget _buildSection() {
    switch (_selectedSection) {
      case 'profile':
        return const ProfileSettingsSection();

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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 24),
            _buildSection(),
          ] else ...[
            Text(
              'Settings',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Manage your profile, AI connection and application.',
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 28),

            _settingsCard(
              icon: Icons.person_outline,
              title: 'Student Profile',
              subtitle: 'Manage your personal and academic information.',
              onTap: () => _openSection('profile'),
            ),

            _settingsCard(
              icon: Icons.smart_toy_outlined,
              title: 'Local AI Configuration',
              subtitle: 'Configure LM Studio and test your AI model.',
              onTap: () => _openSection('ai'),
            ),

            _settingsCard(
              icon: Icons.route_outlined,
              title: 'Roadmap Management',
              subtitle: 'Manage and reset your learning roadmap.',
              onTap: () => _openSection('roadmap'),
            ),

            _settingsCard(
              icon: Icons.storage_outlined,
              title: 'Data Management',
              subtitle: 'Manage locally stored application data.',
              onTap: () => _openSection('data'),
            ),
          ],
        ],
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
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(subtitle),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}