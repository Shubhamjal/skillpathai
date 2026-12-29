import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_connection_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../models/roadmap_model.dart';
import '../../models/skill_model.dart';
import '../../models/task_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/study_plan_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final planProvider = context.watch<StudyPlanProvider>();
    final aiManager = context.watch<AIConnectionManager>();

    final profile = app.studentProfile;
    final firstName = profile?.name.trim().split(' ').first ?? 'Student';
    final greeting = _getGreeting();

    final todayTasks = taskProvider.todayTasks;
    final upcomingDeadlines = [
      ...taskProvider.overdueTasks,
      ...taskProvider.upcomingTasks,
    ].take(4).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // WELCOME + AI ENTRY POINT
              _welcomeSection(context, greeting, firstName, profile, aiManager),

              const SizedBox(height: 24),

              // CAREER GOAL & OVERALL ROADMAP PROGRESS
              _careerCard(context, app, taskProvider),

              const SizedBox(height: 22),

              // LIVE STATISTICS (100% real local data)
              _statisticsSection(context, app, taskProvider, planProvider),

              const SizedBox(height: 28),

              // TODAY'S TASKS & UPCOMING DEADLINES
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 760) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _todayTasksSection(
                            context,
                            todayTasks,
                            taskProvider,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _deadlinesSection(
                            context,
                            upcomingDeadlines,
                            app.phases,
                          ),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _todayTasksSection(context, todayTasks, taskProvider),
                      const SizedBox(height: 24),
                      _deadlinesSection(context, upcomingDeadlines, app.phases),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // ACTIVE ROADMAP PREVIEW & SKILLS OVERVIEW
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 760) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _roadmapSection(context, app)),
                        const SizedBox(width: 20),
                        Expanded(child: _skillsSection(context, app.skills)),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _roadmapSection(context, app),
                      const SizedBox(height: 24),
                      _skillsSection(context, app.skills),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // STUDENT PROFILE SUMMARY
              _studentInformationSection(context, profile),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _welcomeSection(
    BuildContext context,
    String greeting,
    String name,
    dynamic profile,
    AIConnectionManager aiManager,
  ) {
    final theme = Theme.of(context);
    final details = <String>[];
    if (profile != null) {
      if (profile.degree != null) details.add(profile.degree.toString());
      if (profile.branch != null) details.add(profile.branch.toString());
      if (profile.semester != null) {
        details.add('${profile.semester}');
      }
    }
    final subtitle = details.isNotEmpty
        ? details.join(' • ')
        : 'Your personalized SkillPathAI workspace';

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $name',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: () => onNavigate?.call(4),
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(
            aiManager.isConnected ? 'Ask AI (Connected)' : 'Open AI Assistant',
          ),
        ),
      ],
    );
  }

  Widget _careerCard(
    BuildContext context,
    AppProvider app,
    TaskProvider taskProvider,
  ) {
    final goal = app.studentProfile?.careerGoal?.trim().isNotEmpty == true
        ? app.studentProfile!.careerGoal!.trim()
        : app.roadmapTitle;
    final totalDone = app.completedTasks + taskProvider.completedCount;
    final totalItems = app.totalTasks + taskProvider.totalCount;
    final overall = totalItems == 0 ? 0.0 : totalDone / totalItems;
    final percentage = (overall * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6558E8), Color(0xFF8275F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag_outlined, color: Colors.white70, size: 18),
              SizedBox(width: 8),
              Text(
                'CAREER GOAL & OVERALL PROGRESS',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            goal,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Active roadmap: ${app.roadmapTitle} '
            '(${app.completedPhases}/${app.phases.length} phases completed)',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: overall,
                        minHeight: 8,
                        backgroundColor: Colors.white30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$totalDone of $totalItems total learning items completed',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 27,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statisticsSection(
    BuildContext context,
    AppProvider app,
    TaskProvider taskProvider,
    StudyPlanProvider planProvider,
  ) {
    final cards = [
      StatCard(
        title: 'Tracked Skills',
        value: '${app.totalSkills}',
        icon: Icons.psychology_outlined,
        color: Colors.blue,
        subtitle:
            'Avg ${(app.averageSkillProgress * 100).round()}% proficiency',
      ),
      StatCard(
        title: 'Roadmap Phases',
        value: '${app.completedPhases}/${app.phases.length}',
        icon: Icons.route_outlined,
        color: AppTheme.primary,
        subtitle: '${app.completedTasks}/${app.totalTasks} items done',
      ),
      StatCard(
        title: 'Tasks Completed',
        value: '${taskProvider.completedCount}/${taskProvider.totalCount}',
        icon: Icons.task_alt_outlined,
        color: Colors.green,
        subtitle: '${taskProvider.todayTasks.length} due today',
      ),
      StatCard(
        title: 'Planned Hours',
        value: '${planProvider.totalCompletedHours.toStringAsFixed(1)}h',
        icon: Icons.schedule_outlined,
        color: Colors.orange,
        subtitle:
            'of ${planProvider.totalPlannedHours.toStringAsFixed(1)}h scheduled',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 500
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: columns == 1 ? 3.2 : 1.75,
          children: cards,
        );
      },
    );
  }

  Widget _todayTasksSection(
    BuildContext context,
    List<TaskModel> todayTasks,
    TaskProvider taskProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionHeader(
              title: "Today's Tasks",
              subtitle: 'Scheduled for today',
            ),
            TextButton(
              onPressed: () => onNavigate?.call(2),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: todayTasks.isEmpty
                ? _emptyContent(
                    context,
                    'No tasks scheduled for today. Open Tasks to add or generate some with AI.',
                  )
                : Column(
                    children: todayTasks.take(5).map((task) {
                      return CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: task.isCompleted,
                        activeColor: AppTheme.primary,
                        onChanged: (_) =>
                            taskProvider.toggleTaskCompletion(task.id),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          '${task.priority.label} • ${task.estimatedHours.toStringAsFixed(1)}h',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _deadlinesSection(
    BuildContext context,
    List<TaskModel> deadlines,
    List<RoadmapPhaseModel> phases,
  ) {
    final theme = Theme.of(context);
    final nextRoadmapTasks = phases
        .expand((p) => p.tasks.where((t) => !t.completed))
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionHeader(
              title: 'Upcoming Deadlines',
              subtitle: 'Due soon & next milestones',
            ),
            TextButton(
              onPressed: () => onNavigate?.call(3),
              child: const Text('Planner'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: deadlines.isEmpty && nextRoadmapTasks.isEmpty
                ? _emptyContent(context, 'You are all caught up!')
                : Column(
                    children: [
                      ...deadlines.map(
                        (task) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            task.isOverdue
                                ? Icons.warning_amber_rounded
                                : Icons.event_outlined,
                            color: task.isOverdue
                                ? Colors.redAccent
                                : AppTheme.primary,
                          ),
                          title: Text(
                            task.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            task.dueDate != null
                                ? '${task.isOverdue ? "Overdue • " : ""}${DateFormat('dd MMM yyyy').format(task.dueDate!)}'
                                : 'No date',
                            style: TextStyle(
                              fontSize: 11,
                              color: task.isOverdue
                                  ? Colors.redAccent
                                  : theme.hintColor,
                            ),
                          ),
                        ),
                      ),
                      if (deadlines.isEmpty)
                        ...nextRoadmapTasks.map(
                          (task) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.flag_outlined,
                              color: AppTheme.primary,
                            ),
                            title: Text(
                              task.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Next roadmap item • ${task.estimatedHours.toStringAsFixed(1)}h',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _roadmapSection(BuildContext context, AppProvider app) {
    final phases = app.phases;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionHeader(
              title: 'Active Roadmap',
              subtitle: 'Progress by phase',
            ),
            TextButton(
              onPressed: () => onNavigate?.call(1),
              child: const Text('Open'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: phases.isEmpty
                ? _emptyContent(
                    context,
                    'No active roadmap. Open Roadmap to generate one with AI.',
                  )
                : Column(
                    children: phases.take(5).map((phase) {
                      final pct = (phase.progress * 100).round();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    phase.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: phase.progress,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(10),
                              color: pct == 100
                                  ? Colors.green
                                  : AppTheme.primary,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _skillsSection(BuildContext context, List<SkillModel> skills) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionHeader(
              title: 'Skills Overview',
              subtitle: 'Top tracked skills',
            ),
            TextButton(
              onPressed: () => onNavigate?.call(5),
              child: const Text('Manage'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: skills.isEmpty
                ? _emptyContent(context, 'No skills tracked yet.')
                : Column(
                    children: skills.take(5).map((skill) {
                      final p = skill.progress.clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${skill.name} • ${skill.level}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(p * 100).round()}%',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: p,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(10),
                              color: AppTheme.primary,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _studentInformationSection(BuildContext context, dynamic profile) {
    if (profile == null) return const SizedBox.shrink();

    final entries = <MapEntry<String, String>>[];
    void add(String label, dynamic value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        entries.add(MapEntry(label, value.toString()));
      }
    }

    add('College', profile.college);
    add('Degree', profile.degree);
    add('Branch', profile.branch);
    add('Semester', profile.semester);
    add('Graduation Year', profile.graduationYear);
    add('Preferred Role', profile.preferredJobRole);
    add('Domain', profile.preferredDomain);
    if (profile.dailyAvailableHours != null) {
      add('Daily Study Hours', '${profile.dailyAvailableHours} hrs/day');
    }

    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Your Profile',
          subtitle: 'Academic and career summary',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: entries.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.key,
                          style: TextStyle(
                            color: Theme.of(context).hintColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyContent(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
