import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../providers/app_provider.dart';
import '../../onboarding/onboarding_screen.dart';

class ProfileSettingsSection extends StatelessWidget {
  final VoidCallback onThemeToggle;

  const ProfileSettingsSection({super.key, required this.onThemeToggle});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppProvider>().studentProfile;
    final theme = Theme.of(context);

    if (profile == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'No student profile found yet.',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                'Complete onboarding so SkillPath AI can personalize recommendations.',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OnboardingScreen(
                        onThemeToggle: onThemeToggle,
                        isEditing: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Create Student Profile'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    profile.name.isNotEmpty
                        ? profile.name[0].toUpperCase()
                        : 'S',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (profile.careerGoal != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          profile.careerGoal!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                      if (profile.college != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          profile.college!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OnboardingScreen(
                    onThemeToggle: onThemeToggle,
                    isEditing: true,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Full Profile'),
          ),
        ),
        const SizedBox(height: 20),
        _detailCard(context, 'Personal & Education', [
          if (profile.age != null) MapEntry('Age', '${profile.age}'),
          if (profile.dateOfBirth != null)
            MapEntry(
              'Date of Birth',
              DateFormat('dd MMM yyyy').format(profile.dateOfBirth!),
            ),
          if (profile.location != null) MapEntry('Location', profile.location!),
          if (profile.degree != null) MapEntry('Degree', profile.degree!),
          if (profile.branch != null) MapEntry('Branch', profile.branch!),
          if (profile.semester != null) MapEntry('Semester', profile.semester!),
          if (profile.graduationYear != null)
            MapEntry('Graduation Year', '${profile.graduationYear}'),
        ]),
        _detailCard(context, 'Career & Skills', [
          if (profile.preferredJobRole != null)
            MapEntry('Preferred Role', profile.preferredJobRole!),
          if (profile.preferredDomain != null)
            MapEntry('Domain', profile.preferredDomain!),
          if (profile.targetCompanies.isNotEmpty)
            MapEntry('Target Companies', profile.targetCompanies.join(', ')),
          if (profile.programmingLanguages.isNotEmpty)
            MapEntry('Languages', profile.programmingLanguages.join(', ')),
          if (profile.frameworks.isNotEmpty)
            MapEntry('Frameworks', profile.frameworks.join(', ')),
          if (profile.tools.isNotEmpty)
            MapEntry('Tools', profile.tools.join(', ')),
        ]),
        _detailCard(context, 'Learning & AI Preferences', [
          if (profile.dailyAvailableHours != null)
            MapEntry(
              'Daily Study Hours',
              '${profile.dailyAvailableHours} hrs/day',
            ),
          if (profile.learningPreference != null)
            MapEntry('Learning Style', profile.learningPreference!),
          if (profile.preferredLanguage != null)
            MapEntry('Language', profile.preferredLanguage!),
          if (profile.aiResponseStyle != null)
            MapEntry('AI Response Style', profile.aiResponseStyle!),
          if (profile.shortTermGoals.isNotEmpty)
            MapEntry('Short-Term Goals', profile.shortTermGoals.join(', ')),
          if (profile.longTermGoals.isNotEmpty)
            MapEntry('Long-Term Goals', profile.longTermGoals.join(', ')),
        ]),
      ],
    );
  }

  Widget _detailCard(
    BuildContext context,
    String title,
    List<MapEntry<String, String>> entries,
  ) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 20),
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 135,
                      child: Text(
                        entry.key,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
