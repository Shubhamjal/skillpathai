import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../providers/study_plan_provider.dart';
import '../../providers/task_provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final planProvider = context.watch<StudyPlanProvider>();

    final totalDone = app.completedTasks + taskProvider.completedCount;
    final totalAll = app.totalTasks + taskProvider.totalCount;
    final overall = totalAll == 0 ? 0.0 : totalDone / totalAll;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 22),
              _overallProgress(context, overall, totalDone, totalAll),
              const SizedBox(height: 22),
              _statistics(context, app, taskProvider, planProvider),
              const SizedBox(height: 28),
              _sectionTitle(
                'Skill development',
                'Your current progress across tracked skills',
              ),
              const SizedBox(height: 14),
              _skillProgress(context, app),
              const SizedBox(height: 28),
              _sectionTitle(
                'Achievements',
                'Milestones calculated from your actual progress',
              ),
              const SizedBox(height: 14),
              _achievements(context, app, taskProvider, planProvider),
              const SizedBox(height: 28),
              _sectionTitle(
                'Recent completed activity',
                'Completed roadmap items and study tasks',
              ),
              const SizedBox(height: 14),
              _recentActivity(context, app, taskProvider),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Progress',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          'Track your actual growth, study hours, and milestones.',
          style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13),
        ),
      ],
    );
  }

  Widget _overallProgress(
    BuildContext context,
    double progress,
    int completed,
    int total,
  ) {
    final percentage = (progress * 100).round();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5145CD), Color(0xFF8175F0)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OVERALL LEARNING PROGRESS',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$completed of $total items completed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Combines roadmap items and daily study tasks stored locally.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statistics(
    BuildContext context,
    AppProvider app,
    TaskProvider taskProvider,
    StudyPlanProvider planProvider,
  ) {
    final items = [
      ('Skills tracked', '${app.totalSkills}', Icons.code, Colors.blue),
      (
        'Tasks done',
        '${taskProvider.completedCount}/${taskProvider.totalCount}',
        Icons.task_alt,
        Colors.green,
      ),
      (
        'Completed phases',
        '${app.completedPhases}/${app.phases.length}',
        Icons.flag_outlined,
        Colors.purple,
      ),
      (
        'Study hours logged',
        '${planProvider.totalCompletedHours.toStringAsFixed(1)}h',
        Icons.schedule,
        Colors.orange,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 480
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
            mainAxisExtent: 100,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(item.$3, color: item.$4, size: 26),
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
                          const SizedBox(height: 5),
                          Text(
                            item.$2,
                            style: const TextStyle(
                              fontSize: 19,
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

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _skillProgress(BuildContext context, AppProvider app) {
    if (app.skills.isEmpty) {
      return _emptyCard(
        context,
        Icons.code,
        'No skills available',
        'Your tracked skills will appear here.',
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: app.skills.map((skill) {
            final percentage = (skill.progress * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          skill.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: skill.progress.clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${skill.category} • ${skill.level}',
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _achievements(
    BuildContext context,
    AppProvider app,
    TaskProvider taskProvider,
    StudyPlanProvider planProvider,
  ) {
    final totalDone = app.completedTasks + taskProvider.completedCount;
    final achievements = [
      (
        'First Steps',
        'Complete your first learning item',
        Icons.flag,
        Colors.green,
        totalDone >= 1,
      ),
      (
        'Consistent Learner',
        'Complete five learning items',
        Icons.local_fire_department,
        Colors.orange,
        totalDone >= 5,
      ),
      (
        'Phase Finisher',
        'Complete a roadmap phase',
        Icons.school,
        Colors.blue,
        app.completedPhases >= 1,
      ),
      (
        'Study Planner Pro',
        'Complete 3+ scheduled study sessions',
        Icons.calendar_month,
        Colors.teal,
        planProvider.completedSessionsCount >= 3,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: achievements.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 100,
          ),
          itemBuilder: (context, index) {
            final a = achievements[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: a.$4.withValues(alpha: a.$5 ? 0.14 : 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        a.$3,
                        color: a.$5 ? a.$4 : Theme.of(context).disabledColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.$1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.$2,
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.$5 ? 'Unlocked' : 'Locked',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: a.$5
                                  ? Colors.green
                                  : Theme.of(context).hintColor,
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

  Widget _recentActivity(
    BuildContext context,
    AppProvider app,
    TaskProvider taskProvider,
  ) {
    final activities = <String>[
      ...taskProvider.completedTasks.map((t) => 'Task: ${t.title}'),
      ...app.phases.expand(
        (phase) => phase.tasks
            .where((t) => t.completed)
            .map((t) => 'Roadmap: ${t.title}'),
      ),
    ];

    if (activities.isEmpty) {
      return _emptyCard(
        context,
        Icons.history,
        'No completed items yet',
        'Complete a task or roadmap item to see your activity here.',
      );
    }

    final recent = activities.take(6).toList();
    return Card(
      child: Column(
        children: recent.asMap().entries.map((entry) {
          final isLast = entry.key == recent.length - 1;
          return Column(
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0x1A4CAF50),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 20,
                  ),
                ),
                title: Text(
                  entry.value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Completed',
                  style: TextStyle(fontSize: 11),
                ),
              ),
              if (!isLast) const Divider(height: 1, indent: 65),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _emptyCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Center(
          child: Column(
            children: [
              Icon(icon, size: 40, color: Theme.of(context).hintColor),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
