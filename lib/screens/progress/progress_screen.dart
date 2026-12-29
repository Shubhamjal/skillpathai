import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final progress = provider.overallProgress;
        final skills = provider.skills;
        final phases = provider.phases;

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

                  _overallProgress(context, progress),

                  const SizedBox(height: 24),

                  _statistics(context, provider),

                  const SizedBox(height: 30),

                  _sectionTitle(
                    'Skill development',
                    'Your current progress across different skills',
                  ),

                  const SizedBox(height: 16),

                  _skillProgress(context, skills),

                  const SizedBox(height: 30),

                  _sectionTitle(
                    'Achievements',
                    'Milestones based on your actual progress',
                  ),

                  const SizedBox(height: 16),

                  _achievements(context, provider),

                  const SizedBox(height: 30),

                  _sectionTitle(
                    'Recent activity',
                    'Tasks currently completed in your roadmap',
                  ),

                  const SizedBox(height: 16),

                  _recentActivity(context, provider),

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
          'My Progress',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Track your growth, consistency and achievements.',
          style: TextStyle(
            color: Theme.of(context).hintColor,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // OVERALL PROGRESS
  // ------------------------------------------------------------

  Widget _overallProgress(
      BuildContext context,
      double progress,
      ) {
    final percentage = (progress * 100).round();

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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 450;

          final progressIndicator = SizedBox(
            width: 105,
            height: 105,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 9,
                    backgroundColor: Colors.white24,
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Completed',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );

          final information = const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR OVERALL PROGRESS',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Keep moving forward!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Every completed task brings you closer to your career goal. Keep learning consistently.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                progressIndicator,
                const SizedBox(height: 20),
                information,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: information),
              const SizedBox(width: 24),
              progressIndicator,
            ],
          );
        },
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
      _StatData(
        'Skills tracked',
        '${provider.totalSkills}',
        Icons.code,
        Colors.blue,
      ),
      _StatData(
        'Tasks completed',
        '${provider.completedTasks}',
        Icons.task_alt,
        Colors.green,
      ),
      _StatData(
        'Completed phases',
        '${provider.completedPhases}',
        Icons.flag_outlined,
        Colors.purple,
      ),
      _StatData(
        'Learning hours',
        'Not tracked',
        Icons.schedule,
        Colors.orange,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth >= 500
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 115,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      color: item.color,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.value,
                            style: TextStyle(
                              fontSize:
                              item.value.length > 8 ? 14 : 20,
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
  // SECTION TITLE
  // ------------------------------------------------------------

  Widget _sectionTitle(
      String title,
      String subtitle,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // SKILL PROGRESS
  // ------------------------------------------------------------

  Widget _skillProgress(
      BuildContext context,
      List skills,
      ) {
    if (skills.isEmpty) {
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
          children: skills.map<Widget>((skill) {
            final percentage =
            (skill.progress * 100).round();

            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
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
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: skill.progress.clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(
                        AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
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

  // ------------------------------------------------------------
  // ACHIEVEMENTS
  // ------------------------------------------------------------

  Widget _achievements(
      BuildContext context,
      AppProvider provider,
      ) {
    final achievements = [
      _AchievementData(
        'First Steps',
        'Complete your first learning task',
        Icons.flag,
        Colors.green,
        provider.completedTasks >= 1,
      ),
      _AchievementData(
        'Getting Consistent',
        'Complete five learning tasks',
        Icons.local_fire_department,
        Colors.orange,
        provider.completedTasks >= 5,
      ),
      _AchievementData(
        'Phase Finisher',
        'Complete your first roadmap phase',
        Icons.school,
        Colors.blue,
        provider.completedPhases >= 1,
      ),
      _AchievementData(
        'Roadmap Master',
        'Complete your entire roadmap',
        Icons.emoji_events,
        Colors.purple,
        provider.totalTasks > 0 &&
            provider.completedTasks == provider.totalTasks,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
        constraints.maxWidth >= 700 ? 2 : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: achievements.length,
          gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 105,
          ),
          itemBuilder: (context, index) {
            final achievement = achievements[index];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: achievement.color.withValues(
                          alpha:
                          achievement.unlocked ? 0.12 : 0.05,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        achievement.icon,
                        color: achievement.unlocked
                            ? achievement.color
                            : Theme.of(context).disabledColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            achievement.description,
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            achievement.unlocked
                                ? 'Unlocked'
                                : 'Locked',
                            style: TextStyle(
                              fontSize: 10,
                              color: achievement.unlocked
                                  ? Colors.green
                                  : Theme.of(context).hintColor,
                              fontWeight: FontWeight.w600,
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
  // RECENT ACTIVITY
  // ------------------------------------------------------------

  Widget _recentActivity(
      BuildContext context,
      AppProvider provider,
      ) {
    final activities = provider.phases
        .expand((phase) => phase.tasks
        .where((task) => task.completed)
        .map((task) => task.title))
        .toList();

    if (activities.isEmpty) {
      return _emptyCard(
        context,
        Icons.history,
        'No completed tasks yet',
        'Complete a roadmap task to see your progress here.',
      );
    }

    final recentActivities = activities.reversed.take(5).toList();

    return Card(
      child: Column(
        children: recentActivities.asMap().entries.map((entry) {
          final isLast =
              entry.key == recentActivities.length - 1;

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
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
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 65,
                  color: Theme.of(context).dividerColor,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ------------------------------------------------------------
  // EMPTY STATE
  // ------------------------------------------------------------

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
              Icon(
                icon,
                size: 40,
                color: Theme.of(context).hintColor,
              ),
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

// --------------------------------------------------------------
// DATA CLASSES
// --------------------------------------------------------------

class _StatData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatData(
      this.title,
      this.value,
      this.icon,
      this.color,
      );
}

class _AchievementData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const _AchievementData(
      this.title,
      this.description,
      this.icon,
      this.color,
      this.unlocked,
      );
}