import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/roadmap_model.dart';
import '../../models/skill_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/section_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final profile = provider.studentProfile;

    final skills = provider.skills;
    final phases = provider.phases;

    final theme = Theme.of(context);

    final firstName = profile?.name.trim().split(' ').first ?? 'Student';

    final greeting = _getGreeting();

    final upcomingTasks = _getUpcomingTasks(phases);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // WELCOME
          _welcomeSection(
            context,
            greeting,
            firstName,
            profile,
          ),

          const SizedBox(height: 28),

          // CAREER GOAL
          _careerCard(
            context,
            profile?.careerGoal,
            provider.overallProgress,
            provider.completedTasks,
            provider.totalTasks,
          ),

          const SizedBox(height: 25),

          // STATISTICS
          _statisticsSection(
            context,
            provider,
          ),

          const SizedBox(height: 30),

          // ROADMAP
          const SectionHeader(
            title: 'Learning Roadmap',
            subtitle: 'Your current learning journey',
          ),

          const SizedBox(height: 15),

          _roadmapSection(
            context,
            phases,
          ),

          const SizedBox(height: 30),

          // SKILLS AND UPCOMING TASKS
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 750) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _skillsSection(
                        context,
                        skills,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _milestonesSection(
                        context,
                        upcomingTasks,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _skillsSection(
                    context,
                    skills,
                  ),
                  const SizedBox(height: 25),
                  _milestonesSection(
                    context,
                    upcomingTasks,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 30),

          // STUDENT INFORMATION
          _studentInformationSection(
            context,
            profile,
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // =========================================================
  // GREETING
  // =========================================================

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
      ) {
    final theme = Theme.of(context);

    String subtitle = 'Here is your learning overview.';

    if (profile != null) {
      final details = <String>[];

      if (profile.degree != null &&
          profile.degree.toString().trim().isNotEmpty) {
        details.add(profile.degree.toString());
      }

      if (profile.branch != null &&
          profile.branch.toString().trim().isNotEmpty) {
        details.add(profile.branch.toString());
      }

      if (profile.semester != null &&
          profile.semester.toString().trim().isNotEmpty) {
        details.add('Semester ${profile.semester}');
      }

      if (details.isNotEmpty) {
        subtitle = details.join(' • ');
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, $name 👋',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.hintColor,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // CAREER CARD
  // =========================================================

  Widget _careerCard(
      BuildContext context,
      String? careerGoal,
      double progress,
      int completedTasks,
      int totalTasks,
      ) {
    final goal = careerGoal?.trim().isNotEmpty == true
        ? careerGoal!.trim()
        : 'Career goal not set';

    final percentage = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6558E8),
            Color(0xFF8275F5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 450;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.flag_outlined,
                    color: Colors.white70,
                  ),

                  const SizedBox(width: 9),

                  const Text(
                    'YOUR CAREER GOAL',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      fontSize: 11,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.auto_awesome,
                    color: Colors.white70,
                    size: 19,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              Text(
                goal,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Your learning journey towards your career goal.',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 25),

              if (compact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _careerProgress(
                      progress,
                      completedTasks,
                      totalTasks,
                    ),

                    const SizedBox(height: 18),

                    _careerPercentage(percentage),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _careerProgress(
                        progress,
                        completedTasks,
                        totalTasks,
                      ),
                    ),

                    const SizedBox(width: 30),

                    _careerPercentage(percentage),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _careerProgress(
      double progress,
      int completedTasks,
      int totalTasks,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ROADMAP COMPLETION',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.white30,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          '$completedTasks of $totalTasks tasks completed',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _careerPercentage(int percentage) {
    return Text(
      '$percentage%',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 27,
      ),
    );
  }

  // =========================================================
  // STATISTICS
  // =========================================================

  Widget _statisticsSection(
      BuildContext context,
      AppProvider provider,
      ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 750
            ? 3
            : constraints.maxWidth > 400
            ? 2
            : 1;

        final cards = [
          StatCard(
            title: 'Tracked Skills',
            value: provider.totalSkills.toString().padLeft(2, '0'),
            icon: Icons.psychology_outlined,
            color: Colors.blue,
            subtitle: 'Your skill collection',
          ),

          StatCard(
            title: 'Learning Hours',
            value: '—',
            icon: Icons.schedule_outlined,
            color: Colors.orange,
            subtitle: 'Session tracking not available',
          ),

          StatCard(
            title: 'Tasks Completed',
            value: provider.completedTasks.toString(),
            icon: Icons.task_alt_outlined,
            color: Colors.green,
            subtitle: 'Out of ${provider.totalTasks} tasks',
          ),
        ];

        return GridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: columns == 1 ? 3.0 : 1.65,
          children: cards,
        );
      },
    );
  }

  // =========================================================
  // ROADMAP
  // =========================================================

  Widget _roadmapSection(
      BuildContext context,
      List<RoadmapPhaseModel> phases,
      ) {
    if (phases.isEmpty) {
      return _emptyCard(
        context,
        Icons.route_outlined,
        'No roadmap available',
        'Your learning roadmap will appear here.',
      );
    }

    final tasks = <Widget>[];

    for (final phase in phases) {
      for (final task in phase.tasks) {
        if (tasks.length >= 5) break;

        tasks.add(
          _roadmapItem(
            context,
            task,
          ),
        );
      }

      if (tasks.length >= 5) break;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...tasks,

            const SizedBox(height: 10),

            if (phases.isNotEmpty)
              Text(
                '${phases.length} learning phases in your roadmap',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _roadmapItem(
      BuildContext context,
      RoadmapTaskModel task,
      ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Icon(
            task.completed
                ? Icons.check_circle_rounded
                : Icons.circle_outlined,
            color: task.completed
                ? Colors.green
                : AppTheme.primary,
            size: 22,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              task.title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                decoration: task.completed
                    ? TextDecoration.lineThrough
                    : null,
                color: task.completed
                    ? theme.hintColor
                    : null,
              ),
            ),
          ),

          Text(
            task.completed ? 'Completed' : 'Pending',
            style: theme.textTheme.bodySmall?.copyWith(
              color: task.completed
                  ? Colors.green
                  : theme.hintColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SKILLS
  // =========================================================

  Widget _skillsSection(
      BuildContext context,
      List<SkillModel> skills,
      ) {
    final displayedSkills = skills.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Skills Overview',
          subtitle: 'Your current skill levels',
        ),

        const SizedBox(height: 15),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: skills.isEmpty
                ? _emptyContent(
              context,
              'No skills added yet.',
            )
                : Column(
              children: displayedSkills.map((skill) {
                return _skillItem(
                  context,
                  skill,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _skillItem(
      BuildContext context,
      SkillModel skill,
      ) {
    final theme = Theme.of(context);

    final progress = skill.progress.clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  skill.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),

          const SizedBox(height: 5),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              skill.level,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 9),

          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: theme.dividerColor.withValues(
              alpha: 0.2,
            ),
            color: AppTheme.primary,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // UPCOMING TASKS
  // =========================================================

  List<RoadmapTaskModel> _getUpcomingTasks(
      List<RoadmapPhaseModel> phases,
      ) {
    final tasks = <RoadmapTaskModel>[];

    for (final phase in phases) {
      for (final task in phase.tasks) {
        if (!task.completed) {
          tasks.add(task);
        }

        if (tasks.length >= 3) {
          return tasks;
        }
      }
    }

    return tasks;
  }

  Widget _milestonesSection(
      BuildContext context,
      List<RoadmapTaskModel> upcomingTasks,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Upcoming Goals',
          subtitle: 'Your next learning tasks',
        ),

        const SizedBox(height: 15),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: upcomingTasks.isEmpty
                ? _emptyContent(
              context,
              'All roadmap tasks completed!',
            )
                : Column(
              children: [
                for (int i = 0; i < upcomingTasks.length; i++) ...[
                  _milestone(
                    context,
                    upcomingTasks[i],
                  ),

                  if (i != upcomingTasks.length - 1)
                    const Divider(height: 30),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _milestone(
      BuildContext context,
      RoadmapTaskModel task,
      ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.flag_outlined,
            color: AppTheme.primary,
            size: 21,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Upcoming learning task',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // STUDENT INFORMATION
  // =========================================================

  Widget _studentInformationSection(
      BuildContext context,
      dynamic profile,
      ) {
    if (profile == null) return const SizedBox.shrink();

    final information = <MapEntry<String, String>>[];

    void addInformation(String label, dynamic value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        information.add(
          MapEntry(label, value.toString()),
        );
      }
    }

    addInformation('College', profile.college);
    addInformation('Degree', profile.degree);
    addInformation('Branch', profile.branch);
    addInformation('Semester', profile.semester);
    addInformation('Graduation Year', profile.graduationYear);
    addInformation('Preferred Role', profile.preferredJobRole);

    if (information.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Your Profile',
          subtitle: 'Your education and career information',
        ),

        const SizedBox(height: 15),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: information.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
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

                      const SizedBox(width: 15),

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

  // =========================================================
  // EMPTY STATES
  // =========================================================

  Widget _emptyCard(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Icon(
              icon,
              size: 35,
              color: Theme.of(context).hintColor,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subtitle,
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyContent(
      BuildContext context,
      String message,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).hintColor,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}