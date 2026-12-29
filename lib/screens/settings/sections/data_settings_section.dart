import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ai/ai_service.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/study_plan_provider.dart';
import '../../../providers/task_provider.dart';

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
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final tasks = context.watch<TaskProvider>();
    final plans = context.watch<StudyPlanProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Management',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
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
          subtitle: 'Delete all ${app.skills.length} saved skills.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Clear All Skills?',
              'All saved skills and their progress will be deleted.',
            );
            if (!confirmed || !context.mounted) return;
            await context.read<AppProvider>().clearAllSkills();
          },
        ),
        _dataCard(
          icon: Icons.restore,
          title: 'Restore Default Skills',
          subtitle: 'Replace your skills with the starter skill set.',
          onTap: () async {
            await context.read<AppProvider>().restoreDefaultSkills();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Default skills restored.')),
            );
          },
        ),
        _dataCard(
          icon: Icons.task_alt_outlined,
          title: 'Clear Tasks',
          subtitle: 'Delete all ${tasks.totalCount} saved tasks.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Clear All Tasks?',
              'All saved tasks will be deleted permanently.',
            );
            if (!confirmed || !context.mounted) return;
            await context.read<TaskProvider>().clearAllTasks();
          },
        ),
        _dataCard(
          icon: Icons.calendar_month_outlined,
          title: 'Clear Study Plans',
          subtitle: 'Delete all ${plans.plans.length} saved study plans.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Clear All Study Plans?',
              'All scheduled study sessions will be deleted.',
            );
            if (!confirmed || !context.mounted) return;
            await context.read<StudyPlanProvider>().clearAllPlans();
          },
        ),
        _dataCard(
          icon: Icons.chat_bubble_outline,
          title: 'Clear AI Conversations',
          subtitle: 'Delete saved local AI chat history.',
          onTap: () async {
            final confirmed = await _confirm(
              context,
              'Clear AI History?',
              'All saved conversations with SkillPathAI will be deleted.',
            );
            if (!confirmed || !context.mounted) return;
            await context.read<AIService>().clearConversations();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('AI conversation history cleared.')),
            );
          },
        ),
        _dataCard(
          icon: Icons.route_outlined,
          title: 'Delete Roadmap',
          subtitle: 'Remove all saved roadmap phases and items.',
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

        const SizedBox(height: 18),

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
              'Delete profile, skills, roadmap, tasks, study plans, and chat history.',
            ),
            trailing: const Icon(Icons.delete_forever),
            onTap: () async {
              final confirmed = await _confirm(
                context,
                'Factory Reset SkillPathAI?',
                'This will permanently delete all local data. This cannot be undone.',
              );
              if (!confirmed || !context.mounted) return;
              try {
                await context.read<AppProvider>().clearStudentProfile();
                if (!context.mounted) return;
                await context.read<AppProvider>().clearAllSkills();
                if (!context.mounted) return;
                await context.read<AppProvider>().clearRoadmap();
                if (!context.mounted) return;
                await context.read<TaskProvider>().clearAllTasks();
                if (!context.mounted) return;
                await context.read<StudyPlanProvider>().clearAllPlans();
                if (!context.mounted) return;
                await context.read<AIService>().clearConversations();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All local SkillPathAI data cleared.'),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('Reset failed: $e')));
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
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
