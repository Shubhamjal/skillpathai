import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_context_manager.dart';
import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/skill_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/task_provider.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  String _selectedCategory = 'All';
  bool _analyzingGaps = false;
  Map<String, dynamic>? _aiGapResult;
  String? _aiGapError;

  static const List<String> _presetCategories = [
    'Programming',
    'Development',
    'AI & ML',
    'Database',
    'Cloud',
    'Tools',
    'Architecture',
  ];

  IconData _iconForSkill(String iconName) {
    switch (iconName) {
      case 'code':
        return Icons.code;
      case 'terminal':
        return Icons.terminal;
      case 'phone_android':
        return Icons.phone_android;
      case 'storage':
        return Icons.storage;
      case 'psychology':
        return Icons.psychology;
      case 'account_tree':
        return Icons.account_tree;
      case 'cloud':
        return Icons.cloud_outlined;
      default:
        return Icons.workspace_premium_outlined;
    }
  }

  Color _colorForCategory(String category) {
    switch (category) {
      case 'Programming':
        return Colors.blue;
      case 'Development':
        return Colors.teal;
      case 'AI & ML':
        return Colors.deepPurple;
      case 'Database':
        return Colors.indigo;
      case 'Cloud':
        return Colors.orange;
      case 'Tools':
        return Colors.deepOrange;
      default:
        return AppTheme.primary;
    }
  }

  Future<void> _openSkillDialog({SkillModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String category = existing?.category ?? 'Programming';
    double progress = existing?.progress ?? 0.3;

    final result = await showDialog<SkillModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDState) => AlertDialog(
          title: Text(existing == null ? 'Add Skill' : 'Edit Skill'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Skill Name *',
                    hintText: 'e.g. Kotlin, Docker, DSA',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _presetCategories.contains(category)
                      ? category
                      : _presetCategories.first,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _presetCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) =>
                      setDState(() => category = v ?? 'Programming'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Proficiency: ${(progress * 100).round()}% '
                  '(${AppProvider.levelFromProgress(progress)})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  value: progress,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  label: '${(progress * 100).round()}%',
                  onChanged: (v) => setDState(() => progress = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final model = existing != null
                    ? existing.copyWith(
                        name: name,
                        category: category,
                        progress: progress,
                        level: AppProvider.levelFromProgress(progress),
                      )
                    : SkillModel(
                        id: 'sk_${DateTime.now().microsecondsSinceEpoch}',
                        name: name,
                        category: category,
                        level: AppProvider.levelFromProgress(progress),
                        progress: progress,
                        iconName: category == 'Database'
                            ? 'storage'
                            : category == 'AI & ML'
                            ? 'psychology'
                            : category == 'Development'
                            ? 'phone_android'
                            : category == 'Cloud'
                            ? 'cloud'
                            : 'code',
                      );
                Navigator.pop(ctx, model);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();

    if (result == null || !mounted) return;
    final provider = context.read<AppProvider>();
    if (existing == null) {
      final added = await provider.addSkill(result);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Added skill "${result.name}".'
                : 'Skill "${result.name}" already exists.',
          ),
        ),
      );
    } else {
      await provider.updateSkill(result);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Updated "${result.name}".')));
    }
  }

  Future<void> _confirmDelete(SkillModel skill) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Skill?'),
            content: Text('Remove "${skill.name}" from your tracked skills?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed && mounted) {
      await context.read<AppProvider>().deleteSkill(skill.id);
    }
  }

  Future<void> _runSkillGapAnalysis() async {
    setState(() {
      _analyzingGaps = true;
      _aiGapError = null;
    });

    try {
      final app = context.read<AppProvider>();
      final taskProvider = context.read<TaskProvider>();
      final ai = context.read<AIService>();

      final ctx = AIContextManager.buildContextMap(
        profile: app.studentProfile,
        skills: app.skills,
        phases: app.phases,
        roadmapTitle: app.roadmapTitle,
        tasks: taskProvider.tasks,
      );

      final result = await ai.generateJSON(
        prompt:
            'Perform a skill-gap analysis for this student based on their career goal '
            'and current skills. Recommend high-impact missing skills and practice projects. '
            'Return ONLY valid JSON following the schema.',
        task: AITaskType.skillGapAnalysis,
        schemaInstructions: AIPromptManager.skillGapJsonSchema,
        studentContext: ctx,
      );

      if (!mounted) return;
      setState(() => _aiGapResult = result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiGapError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _analyzingGaps = false);
    }
  }

  Future<void> _approveRecommendedSkill(Map<String, dynamic> rec) async {
    final name = rec['name']?.toString().trim() ?? '';
    if (name.isEmpty) return;
    final category = rec['category']?.toString().trim() ?? 'Development';

    final ok = await context.read<AppProvider>().addSkill(
      SkillModel(
        id: 'sk_ai_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        category: category,
        level: 'Beginner',
        progress: 0.1,
        iconName: category == 'Database'
            ? 'storage'
            : category == 'AI & ML'
            ? 'psychology'
            : category == 'Cloud'
            ? 'cloud'
            : 'code',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Added "$name" to your skills.'
              : '"$name" is already in your skills.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final categories = provider.skillCategories;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }
    final filteredSkills = provider.getSkillsByCategory(_selectedCategory);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 22),
              _buildSummary(context, provider),
              const SizedBox(height: 24),

              // AI Skill-Gap Suggestions (kept separate until approved!)
              if (_aiGapError != null)
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _aiGapError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),

              if (_aiGapResult != null) _buildGapSuggestionsCard(context),

              const Text(
                'Skill categories',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildCategoryFilters(context, categories),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your skills',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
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
              const SizedBox(height: 14),
              _buildSkillGrid(context, filteredSkills),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
              'My Skills',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Track abilities, update proficiency, and analyze gaps with AI.',
              style: TextStyle(
                color: Theme.of(context).hintColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: _analyzingGaps ? null : _runSkillGapAnalysis,
              icon: _analyzingGaps
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(
                _analyzingGaps ? 'Analyzing...' : 'AI Skill-Gap Analysis',
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openSkillDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Skill'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGapSuggestionsCard(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _aiGapResult?['summary']?.toString() ?? '';
    final rawRecs = _aiGapResult?['recommendations'];
    final recs = rawRecs is List
        ? rawRecs
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : <Map<String, dynamic>>[];

    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'AI Skill-Gap Suggestions (Review before adding)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _aiGapResult = null),
                ),
              ],
            ),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(summary, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            ...recs.map((rec) {
              final name = rec['name']?.toString() ?? '';
              final reason = rec['reason']?.toString() ?? '';
              final project = rec['suggestedProject']?.toString() ?? '';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    '$name (${rec['category'] ?? 'General'})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '$reason${project.isNotEmpty ? '\nProject: $project' : ''}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () => _approveRecommendedSkill(rec),
                    child: const Text('Add'),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, AppProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 550;
        final cards = [
          _summaryCard(
            context,
            Icons.psychology_outlined,
            'Total skills',
            '${provider.totalSkills}',
            'Skills tracked locally',
          ),
          _summaryCard(
            context,
            Icons.trending_up,
            'Average level',
            '${(provider.averageSkillProgress * 100).round()}%',
            'Overall proficiency',
          ),
          _summaryCard(
            context,
            Icons.workspace_premium_outlined,
            'Strong skills',
            '${provider.strongSkills}',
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
              .asMap()
              .entries
              .map(
                (entry) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: entry.key == cards.length - 1 ? 0 : 12,
                    ),
                    child: entry.value,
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
            Icon(icon, color: AppTheme.primary, size: 25),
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

  Widget _buildCategoryFilters(BuildContext context, List<String> categories) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedCategory = category),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSkillGrid(
    BuildContext context,
    List<SkillModel> filteredSkills,
  ) {
    if (filteredSkills.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Center(
            child: Column(
              children: [
                const Text('No skills tracked in this category yet.'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _openSkillDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Skill'),
                ),
              ],
            ),
          ),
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
            mainAxisExtent: 195,
          ),
          itemBuilder: (context, index) =>
              _buildSkillCard(context, filteredSkills[index]),
        );
      },
    );
  }

  Widget _buildSkillCard(BuildContext context, SkillModel skill) {
    final color = _colorForCategory(skill.category);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openSkillDialog(existing: skill),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      _iconForSkill(skill.iconName),
                      color: color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      skill.level,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    onPressed: () => _openSkillDialog(existing: skill),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline, size: 17),
                    onPressed: () => _confirmDelete(skill),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                skill.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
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
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: skill.progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
