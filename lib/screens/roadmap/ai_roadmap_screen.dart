import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_context_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/roadmap_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/task_provider.dart';
import '../../workflows/roadmap/roadmap_workflow.dart';

class AIRoadmapScreen extends StatefulWidget {
  const AIRoadmapScreen({super.key});

  @override
  State<AIRoadmapScreen> createState() => _AIRoadmapScreenState();
}

class _AIRoadmapScreenState extends State<AIRoadmapScreen> {
  final _goalController = TextEditingController();
  final _notesController = TextEditingController();

  bool _generating = false;
  bool _saving = false;
  String? _error;
  RoadmapModel? _draft;

  static const List<String> _presets = [
    'Become an Android Developer',
    'Learn Flutter Development',
    'Prepare for Campus Placements',
    'Learn Kotlin from Scratch',
    'Become a Backend Developer',
    'Prepare for DSA Interviews',
    'Learn AI and Machine Learning',
  ];

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppProvider>().studentProfile;
    if (profile?.careerGoal?.trim().isNotEmpty == true) {
      _goalController.text = profile!.careerGoal!.trim();
    }
  }

  @override
  void dispose() {
    _goalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final goal = _goalController.text.trim();
    if (goal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter or select a learning goal.'),
        ),
      );
      return;
    }

    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final app = context.read<AppProvider>();
      final tasks = context.read<TaskProvider>();
      final workflow = RoadmapWorkflow(context.read<AIService>());

      final ctx = AIContextManager.buildContextMap(
        profile: app.studentProfile,
        skills: app.skills,
        phases: app.phases,
        roadmapTitle: app.roadmapTitle,
        tasks: tasks.tasks,
      );

      final draft = await workflow.generateRoadmap(
        goal: goal,
        studentContext: ctx,
        focusNotes: _notesController.text.trim(),
      );

      if (!mounted) return;
      setState(() {
        _draft = draft;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _approveAndSave() async {
    final draft = _draft;
    if (draft == null || draft.phases.isEmpty) return;

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Replace Current Roadmap?'),
            content: Text(
              'Saving "${draft.title}" will replace your active roadmap '
              '(${draft.phases.length} phases, ${draft.totalTasks} tasks). '
              'Continue?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Approve & Save'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await context.read<AppProvider>().replaceRoadmap(
        draft.phases,
        title: draft.title,
        description: draft.description,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved roadmap "${draft.title}" locally.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save roadmap: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editTextDialog({
    required String title,
    required String initialValue,
    required ValueChanged<String> onSaved,
    int maxLines = 1,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty) {
      onSaved(result);
    }
  }

  Future<void> _addTaskDialog(int phaseIndex) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final hoursCtrl = TextEditingController(text: '2');
    String priority = 'medium';

    final created = await showDialog<RoadmapTaskModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDState) => AlertDialog(
          title: const Text('Add Task to Phase'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Task Title *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Estimated Hours',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'high', child: Text('High')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                  ],
                  onChanged: (v) => setDState(() => priority = v ?? 'medium'),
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
                final t = titleCtrl.text.trim();
                if (t.isEmpty) return;
                final h = (double.tryParse(hoursCtrl.text.trim()) ?? 2.0).clamp(
                  0.5,
                  40.0,
                );
                Navigator.pop(
                  ctx,
                  RoadmapTaskModel(
                    id: 'rt_manual_${DateTime.now().microsecondsSinceEpoch}',
                    title: t,
                    description: descCtrl.text.trim(),
                    estimatedHours: h,
                    priority: priority,
                  ),
                );
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
    hoursCtrl.dispose();

    if (created != null && _draft != null) {
      final phases = List<RoadmapPhaseModel>.from(_draft!.phases);
      final phase = phases[phaseIndex];
      phases[phaseIndex] = phase.copyWith(tasks: [...phase.tasks, created]);
      setState(() {
        _draft = _draft!.copyWith(phases: phases);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _draft == null ? 'AI Roadmap Generator' : 'Preview & Edit Roadmap',
        ),
        actions: [
          if (_draft != null)
            TextButton.icon(
              onPressed: _generating ? null : _generate,
              icon: const Icon(Icons.refresh),
              label: const Text('Regenerate'),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: _draft == null
                  ? _buildRequestForm(theme)
                  : _buildPreview(theme, _draft!),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _draft == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() => _draft = null),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _approveAndSave,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(
                          _saving ? 'Saving...' : 'Approve & Save Roadmap',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRequestForm(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Generate a Personalized Roadmap',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Your profile, existing skills, skill levels, graduation year, '
                  'and daily study hours are sent automatically to your local LM Studio model. '
                  'Nothing is saved until you review and approve the preview.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _goalController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Learning / Career Goal *',
                    hintText: 'e.g. Become an Android Developer in 6 months',
                    prefixIcon: const Icon(Icons.flag_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Quick Presets',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presets.map((preset) {
                    return ActionChip(
                      label: Text(preset, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        setState(() => _goalController.text = preset);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Additional Focus / Constraints (optional)',
                    hintText: 'e.g. Focus on hands-on projects, include interview prep',
                    prefixIcon: const Icon(Icons.tune),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _generating ? null : _generate,
                    icon: _generating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      _generating
                          ? 'Generating Structured Roadmap...'
                          : 'Generate Roadmap Draft',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SelectableText(
                      _error!,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPreview(ThemeData theme, RoadmapModel draft) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Chip(
                      avatar: Icon(Icons.preview_outlined, size: 16),
                      label: Text('DRAFT — NOT SAVED YET'),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Edit title',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        _editTextDialog(
                          title: 'Edit Roadmap Title',
                          initialValue: draft.title,
                          onSaved: (value) {
                            setState(
                              () => _draft = draft.copyWith(title: value),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  draft.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (draft.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(draft.description),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _summaryChip(
                      Icons.layers_outlined,
                      '${draft.phases.length} phases',
                    ),
                    _summaryChip(
                      Icons.checklist_outlined,
                      '${draft.totalTasks} tasks',
                    ),
                    _summaryChip(
                      Icons.schedule_outlined,
                      '${draft.totalEstimatedHours.toStringAsFixed(0)} est. hrs',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        ...draft.phases.asMap().entries.map((entry) {
          final pIndex = entry.key;
          final phase = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: AppTheme.primary.withValues(
                          alpha: 0.14,
                        ),
                        child: Text(
                          '${pIndex + 1}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              phase.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${phase.duration} • ${phase.subtitle}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit phase title',
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        onPressed: () {
                          _editTextDialog(
                            title: 'Edit Phase Title',
                            initialValue: phase.title,
                            onSaved: (value) {
                              final phases = List<RoadmapPhaseModel>.from(
                                draft.phases,
                              );
                              phases[pIndex] = phase.copyWith(title: value);
                              setState(
                                () => _draft = draft.copyWith(phases: phases),
                              );
                            },
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Remove phase',
                        icon: const Icon(Icons.delete_outline, size: 19),
                        onPressed: draft.phases.length <= 1
                            ? null
                            : () {
                                final phases = List<RoadmapPhaseModel>.from(
                                  draft.phases,
                                )..removeAt(pIndex);
                                setState(
                                  () => _draft = draft.copyWith(phases: phases),
                                );
                              },
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  ...phase.tasks.asMap().entries.map((tEntry) {
                    final tIndex = tEntry.key;
                    final task = tEntry.value;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        task.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (task.description.isNotEmpty)
                            Text(task.description),
                          const SizedBox(height: 3),
                          Text(
                            '${task.estimatedHours.toStringAsFixed(1)} hrs • '
                            'Priority: ${task.priority.toUpperCase()}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _priorityColor(task.priority),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit task title',
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () {
                              _editTextDialog(
                                title: 'Edit Task Title',
                                initialValue: task.title,
                                onSaved: (value) {
                                  final phases = List<RoadmapPhaseModel>.from(
                                    draft.phases,
                                  );
                                  final tasks = List<RoadmapTaskModel>.from(
                                    phase.tasks,
                                  );
                                  tasks[tIndex] = task.copyWith(title: value);
                                  phases[pIndex] = phase.copyWith(tasks: tasks);
                                  setState(
                                    () =>
                                        _draft = draft.copyWith(phases: phases),
                                  );
                                },
                              );
                            },
                          ),
                          IconButton(
                            tooltip: 'Remove task',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: phase.tasks.length <= 1
                                ? null
                                : () {
                                    final phases = List<RoadmapPhaseModel>.from(
                                      draft.phases,
                                    );
                                    final tasks = List<RoadmapTaskModel>.from(
                                      phase.tasks,
                                    )..removeAt(tIndex);
                                    phases[pIndex] = phase.copyWith(
                                      tasks: tasks,
                                    );
                                    setState(
                                      () => _draft = draft.copyWith(
                                        phases: phases,
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _addTaskDialog(pIndex),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Task'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _summaryChip(IconData icon, String label) {
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(icon, size: 16),
      label: Text(label),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.redAccent;
      case 'low':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }
}
