import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  String selectedCategory = 'All';

  final List<SkillItem> skills = [
    SkillItem(
      name: 'Python',
      category: 'Programming',
      level: 'Advanced',
      progress: 0.85,
      icon: Icons.code,
      color: Colors.blue,
    ),
    SkillItem(
      name: 'C++',
      category: 'Programming',
      level: 'Intermediate',
      progress: 0.65,
      icon: Icons.terminal,
      color: Colors.orange,
    ),
    SkillItem(
      name: 'Dart',
      category: 'Programming',
      level: 'Intermediate',
      progress: 0.60,
      icon: Icons.flutter_dash,
      color: Colors.lightBlue,
    ),
    SkillItem(
      name: 'Flutter',
      category: 'Development',
      level: 'Intermediate',
      progress: 0.70,
      icon: Icons.phone_android,
      color: Colors.cyan,
    ),
    SkillItem(
      name: 'SQL',
      category: 'Database',
      level: 'Beginner',
      progress: 0.35,
      icon: Icons.storage,
      color: Colors.purple,
    ),
    SkillItem(
      name: 'Machine Learning',
      category: 'AI & ML',
      level: 'Beginner',
      progress: 0.25,
      icon: Icons.psychology,
      color: Colors.deepPurple,
    ),
    SkillItem(
      name: 'Data Structures',
      category: 'Programming',
      level: 'Intermediate',
      progress: 0.55,
      icon: Icons.account_tree,
      color: Colors.green,
    ),
    SkillItem(
      name: 'Git & GitHub',
      category: 'Development',
      level: 'Intermediate',
      progress: 0.60,
      icon: Icons.cloud_outlined,
      color: Colors.deepOrange,
    ),
  ];

  final List<String> categories = [
    'All',
    'Programming',
    'Development',
    'AI & ML',
    'Database',
  ];

  @override
  Widget build(BuildContext context) {
    final filteredSkills = selectedCategory == 'All'
        ? skills
        : skills
        .where((skill) => skill.category == selectedCategory)
        .toList();

    final averageProgress = skills.isEmpty
        ? 0.0
        : skills.fold<double>(
      0,
          (sum, skill) => sum + skill.progress,
    ) /
        skills.length;

    final advancedCount =
        skills.where((skill) => skill.progress >= 0.75).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildSummary(
                context,
                averageProgress,
                advancedCount,
              ),
              const SizedBox(height: 30),
              const Text(
                'Skill categories',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              _buildCategoryFilters(context),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your skills',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredSkills.length} skills',
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSkillGrid(context, filteredSkills),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Skills',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Track your abilities and identify areas to improve.',
          style: TextStyle(
            color: Theme.of(context).hintColor,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(
      BuildContext context,
      double averageProgress,
      int advancedCount,
      ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 550;

        final cards = [
          _summaryCard(
            context,
            Icons.psychology_outlined,
            'Total skills',
            '${skills.length}',
            'Skills tracked',
          ),
          _summaryCard(
            context,
            Icons.trending_up,
            'Average level',
            '${(averageProgress * 100).round()}%',
            'Overall proficiency',
          ),
          _summaryCard(
            context,
            Icons.workspace_premium_outlined,
            'Strong skills',
            '$advancedCount',
            'Above 75% progress',
          ),
        ];

        if (narrow) {
          return Column(
            children: cards
                .map(
                  (card) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: card,
              ),
            )
                .toList(),
          );
        }

        return Row(
          children: cards
              .map(
                (card) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: card,
              ),
            ),
          )
              .toList(),
        );
      },
    );
  }

  Widget _summaryCard(
      BuildContext context,
      IconData icon,
      String title,
      String value,
      String subtitle,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppTheme.primary,
              size: 25,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  selectedCategory = category;
                });
              },
              selectedColor: AppTheme.primary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                color: isSelected
                    ? AppTheme.primary
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppTheme.primary
                    : Theme.of(context).dividerColor,
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSkillGrid(
      BuildContext context,
      List<SkillItem> filteredSkills,
      ) {
    if (filteredSkills.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text('No skills found in this category.'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 3
            : constraints.maxWidth >= 550
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredSkills.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 175,
          ),
          itemBuilder: (context, index) {
            return _buildSkillCard(
              context,
              filteredSkills[index],
            );
          },
        );
      },
    );
  }

  Widget _buildSkillCard(
      BuildContext context,
      SkillItem skill,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: skill.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    skill.icon,
                    color: skill.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  skill.level,
                  style: TextStyle(
                    color: skill.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              skill.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              skill.category,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).hintColor,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Proficiency',
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                Text(
                  '${(skill.progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: skill.progress,
                minHeight: 6,
                backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  skill.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkillItem {
  final String name;
  final String category;
  final String level;
  final double progress;
  final IconData icon;
  final Color color;

  const SkillItem({
    required this.name,
    required this.category,
    required this.level,
    required this.progress,
    required this.icon,
    required this.color,
  });
}