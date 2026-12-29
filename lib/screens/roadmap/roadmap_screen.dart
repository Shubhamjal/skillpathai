import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/roadmap_model.dart';
import '../../providers/app_provider.dart';
import '../tasks/ai_task_generator_screen.dart';
import 'ai_roadmap_screen.dart';

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final phases = provider.phases;
        final profile = provider.studentProfile;

        final careerGoal = profile?.careerGoal?.trim().isNotEmpty == true
            ? profile!.careerGoal!.trim()
            : profile?.preferredJobRole?.trim().isNotEmpty == true
            ? profile!.preferredJobRole!.trim()
            : provider.roadmapTitle;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context, provider),
                  const SizedBox(height: 22),
                  _goalCard(
                    context,
                    provider.roadmapTitle,
                    careerGoal,
                    provider.roadmapDescription,
                    provider.overallProgress,
                  ),
                  const SizedBox(height: 22),
                  _statistics(context, provider),
                  const SizedBox(height: 28),
                  const Text(
                    'Your learning phases',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Complete items to track progress or break any phase into daily tasks with AI.',
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (phases.isEmpty)
                    _emptyRoadmap(context)
                  else
                    ...phases.asMap().entries.map(
                      (entry) =>
                          _phaseCard(context, entry.value, entry.key, provider),
                    ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, AppProvider provider) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Roadmap',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              'Your personal learning and career journey.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AIRoadmapScreen()),
            );
          },
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: const Text('Generate with AI'),
        ),
      ],
    );
  }

  Widget _goalCard(
    BuildContext context,
    String title,
    String careerGoal,
    String description,
    double progress,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5145CD), Color(0xFF8175F0)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            careerGoal,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overall completion',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statistics(BuildContext context, AppProvider provider) {
    final items = [
      ('Total items', '${provider.totalTasks}', Icons.assignment_outlined),
      ('Completed', '${provider.completedTasks}', Icons.check_circle_outline),
      (
        'Completed phases',
        '${provider.completedPhases}/${provider.phases.length}',
        Icons.flag_outlined,
      ),
      (
        'Est. Hours',
        '${provider.completedRoadmapHours.toStringAsFixed(0)}/${provider.totalRoadmapHours.toStringAsFixed(0)}h',
        Icons.schedule_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 4
            : constraints.maxWidth >= 460
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 92,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(item.$3, color: AppTheme.primary, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.$2,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _phaseCard(
    BuildContext context,
    RoadmapPhaseModel phase,
    int index,
    AppProvider provider,
  ) {
    final completed = phase.tasks.isNotEmpty && phase.progress == 1.0;
    final started = phase.progress > 0 && !completed;

    final status = completed
        ? 'Completed'
        : started
        ? 'In progress'
        : 'Upcoming';

    final statusColor = completed
        ? Colors.green
        : started
        ? AppTheme.primary
        : Theme.of(context).hintColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ExpansionTile(
        initiallyExpanded: index == 0,
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.12),
          child: Icon(
            completed ? Icons.check : Icons.school_outlined,
            color: statusColor,
          ),
        ),
        title: Text(
          phase.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            phase.subtitle,
            style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor),
          ),
        ),
        trailing: Text(
          status,
          style: TextStyle(
            color: statusColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${phase.tasks.where((t) => t.completed).length}/${phase.tasks.length} items completed',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${phase.duration} • ${phase.totalEstimatedHours.toStringAsFixed(0)}h',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: phase.progress,
            minHeight: 6,
            backgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
          const SizedBox(height: 12),
          ...phase.tasks.map(
            (task) => _taskTile(context, phase, task, provider),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AITaskGeneratorScreen(
                      initialPhase: phase,
                      initialPrompt:
                          'Break the "${phase.title}" phase into smaller actionable study tasks',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: const Text('Break into Daily Tasks'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskTile(
    BuildContext context,
    RoadmapPhaseModel phase,
    RoadmapTaskModel task,
    AppProvider provider,
  ) {
    final priorityColor = task.priority == 'high'
        ? Colors.redAccent
        : task.priority == 'low'
        ? Colors.green
        : Colors.orange;

    return CheckboxListTile(
      value: task.completed,
      contentPadding: EdgeInsets.zero,
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppTheme.primary,
      title: Text(
        task.title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          decoration: task.completed
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: task.completed ? Theme.of(context).hintColor : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.description.isNotEmpty)
            Text(
              task.description,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).hintColor,
              ),
            ),
          Text(
            '${task.estimatedHours.toStringAsFixed(1)}h • ${task.priority.toUpperCase()}',
            style: TextStyle(
              fontSize: 10,
              color: task.completed
                  ? Theme.of(context).hintColor
                  : priorityColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      onChanged: (_) => provider.toggleTask(phase.id, task.id),
    );
  }

  Widget _emptyRoadmap(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.route_outlined,
            size: 48,
            color: Theme.of(context).hintColor,
          ),
          const SizedBox(height: 14),
          const Text(
            'No roadmap available yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Generate a personalized roadmap with AI or restore the default one in Settings.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AIRoadmapScreen()),
                  );
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate with AI'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    context.read<AppProvider>().restoreDefaultRoadmap(),
                icon: const Icon(Icons.restore),
                label: const Text('Restore Default'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
