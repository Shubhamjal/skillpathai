import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../models/roadmap_model.dart';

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
            : 'Your Career Journey';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),

                  const SizedBox(height: 24),

                  _goalCard(
                    context,
                    careerGoal,
                    provider.overallProgress,
                  ),

                  const SizedBox(height: 24),

                  _statistics(context, provider),

                  const SizedBox(height: 30),

                  const Text(
                    'Your learning journey',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Complete tasks to progress through your roadmap.',
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (phases.isEmpty)
                    _emptyRoadmap(context)
                  else
                    ...phases.asMap().entries.map(
                          (entry) => _phaseCard(
                        context,
                        entry.value,
                        entry.key,
                        provider,
                      ),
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

  // ------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Roadmap',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your personal learning and career journey.',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).hintColor,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // CAREER GOAL CARD
  // ------------------------------------------------------------

  Widget _goalCard(
      BuildContext context,
      String careerGoal,
      double progress,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5145CD),
            Color(0xFF8175F0),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.flag_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Text(
                'YOUR CAREER GOAL',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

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

          const Text(
            'Build knowledge, complete projects and develop job-ready skills.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overall completion',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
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
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // STATISTICS
  // ------------------------------------------------------------

  Widget _statistics(
      BuildContext context,
      AppProvider provider,
      ) {
    final items = [
      (
      'Total tasks',
      '${provider.totalTasks}',
      Icons.assignment_outlined,
      ),
      (
      'Completed',
      '${provider.completedTasks}',
      Icons.check_circle_outline,
      ),
      (
      'Completed phases',
      '${provider.completedPhases}',
      Icons.flag_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 650 ? 3 : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 100,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      item.$3,
                      color: AppTheme.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.$2,
                            style: const TextStyle(
                              fontSize: 20,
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

  // ------------------------------------------------------------
  // ROADMAP PHASE CARD
  // ------------------------------------------------------------

  Widget _phaseCard(
      BuildContext context,
      RoadmapPhaseModel phase,
      int index,
      AppProvider provider,
      ) {
    final completed = phase.progress == 1.0;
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
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 8,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          18,
          0,
          18,
          18,
        ),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.12),
          child: Icon(
            completed ? Icons.check : Icons.school_outlined,
            color: statusColor,
          ),
        ),
        title: Text(
          phase.title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            phase.subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).hintColor,
            ),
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
                '${phase.tasks.where((task) => task.completed).length}/${phase.tasks.length} tasks completed',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                phase.duration,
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
            backgroundColor:
            Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppTheme.primary,
            ),
          ),

          const SizedBox(height: 15),

          ...phase.tasks.map(
                (task) => _taskTile(
              context,
              phase,
              task,
              provider,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // TASK CHECKBOX
  // ------------------------------------------------------------

  Widget _taskTile(
      BuildContext context,
      RoadmapPhaseModel phase,
      RoadmapTaskModel task,
      AppProvider provider,
      ) {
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
          decoration: task.completed
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: task.completed
              ? Theme.of(context).hintColor
              : null,
        ),
      ),
      onChanged: (_) {
        provider.toggleTask(
          phase.id,
          task.id,
        );
      },
    );
  }

  // ------------------------------------------------------------
  // EMPTY ROADMAP
  // ------------------------------------------------------------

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
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your learning roadmap will appear here once it has been created.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}