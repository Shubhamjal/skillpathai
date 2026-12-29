import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/app_provider.dart';

class RoadmapSettingsSection extends StatelessWidget {
  const RoadmapSettingsSection({super.key});

  Future<bool> _confirm(
      BuildContext context,
      String title,
      String message,
      ) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Roadmap Management',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _stat(
                  'Total Phases',
                  '${provider.phases.length}',
                  Icons.layers_outlined,
                ),
                const Divider(),
                _stat(
                  'Total Tasks',
                  '${provider.totalTasks}',
                  Icons.task_alt,
                ),
                const Divider(),
                _stat(
                  'Completed Tasks',
                  '${provider.completedTasks}',
                  Icons.check_circle_outline,
                ),
                const Divider(),
                _stat(
                  'Overall Progress',
                  '${(provider.overallProgress * 100).toStringAsFixed(1)}%',
                  Icons.trending_up,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        _action(
          context,
          title: 'Reset Task Progress',
          subtitle: 'Mark all roadmap tasks as incomplete.',
          icon: Icons.restart_alt,
          color: Colors.orange,
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Reset Progress?',
              'All completed tasks will become incomplete. '
                  'Your roadmap structure will remain unchanged.',
            );

            if (!confirmed || !context.mounted) return;

            await context.read<AppProvider>().resetRoadmapProgress();
          },
        ),

        _action(
          context,
          title: 'Restore Default Roadmap',
          subtitle: 'Replace your current roadmap with the default roadmap.',
          icon: Icons.restore,
          color: Colors.blue,
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Restore Default Roadmap?',
              'Your current roadmap and its progress will be replaced.',
            );

            if (!confirmed || !context.mounted) return;

            await context.read<AppProvider>().restoreDefaultRoadmap();
          },
        ),

        _action(
          context,
          title: 'Delete Roadmap',
          subtitle: 'Permanently remove your saved roadmap.',
          icon: Icons.delete_outline,
          color: Colors.red,
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Delete Roadmap?',
              'This will delete all roadmap phases and tasks.',
            );

            if (!confirmed || !context.mounted) return;

            await context.read<AppProvider>().clearRoadmap();
          },
        ),
      ],
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _action(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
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