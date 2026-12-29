import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/app_provider.dart';

class DataSettingsSection extends StatelessWidget {
  const DataSettingsSection({super.key});

  Future<bool> _confirm(
      BuildContext context,
      String title,
      String message,
      ) async {
    return await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
        false;
  }

  Future<void> _clearSkills(AppProvider provider) async {
    final ids = provider.skills.map((skill) => skill.id).toList();

    for (final id in ids) {
      await provider.deleteSkill(id);
    }
  }

  Future<void> _clearAll(AppProvider provider) async {
    await provider.clearStudentProfile();
    await _clearSkills(provider);
    await provider.clearRoadmap();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Management',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Manage information stored locally on this device.'),
        const SizedBox(height: 20),

        _dataCard(
          icon: Icons.person_remove_outlined,
          title: 'Delete Student Profile',
          subtitle: 'Remove your saved personal and academic profile.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Delete Student Profile?',
              'Your saved student profile will be deleted.',
            );

            if (!confirmed || !context.mounted) return;

            await context.read<AppProvider>().clearStudentProfile();
          },
        ),

        _dataCard(
          icon: Icons.psychology_outlined,
          title: 'Clear Skills',
          subtitle: 'Delete all ${provider.skills.length} saved skills.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Clear All Skills?',
              'All saved skills and their progress will be deleted.',
            );

            if (!confirmed || !context.mounted) return;

            await _clearSkills(context.read<AppProvider>());
          },
        ),

        _dataCard(
          icon: Icons.route_outlined,
          title: 'Delete Roadmap',
          subtitle: 'Remove all saved roadmap phases and tasks.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Delete Roadmap?',
              'Your complete saved roadmap will be deleted.',
            );

            if (!confirmed || !context.mounted) return;

            await context.read<AppProvider>().clearRoadmap();
          },
        ),

        const SizedBox(height: 20),

        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            title: const Text(
              'Factory Reset',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Delete your profile, skills and roadmap from this device.',
            ),
            trailing: const Icon(Icons.delete_forever),
            onTap: () async {
              final confirmed = await _confirm(
                context,
                'Factory Reset SkillPathAI?',
                'This will permanently delete your saved profile, '
                    'skills and roadmap. This action cannot be undone.',
              );

              if (!confirmed || !context.mounted) return;

              try {
                await _clearAll(context.read<AppProvider>());

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Local SkillPathAI data cleared.'),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Reset failed: $e')),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _dataCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}