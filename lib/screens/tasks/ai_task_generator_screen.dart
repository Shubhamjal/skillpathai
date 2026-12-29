import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_context_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../models/roadmap_model.dart';
import '../../models/task_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/task_provider.dart';
import '../../workflows/tasks/task_validator.dart';
import '../../workflows/tasks/task_workflow.dart';

class AITaskGeneratorScreen extends StatefulWidget {
  final RoadmapPhaseModel? initialPhase;
  final String? initialPrompt;

  const AITaskGeneratorScreen({
    super.key,
    this.initialPhase,
    this.initialPrompt,
  });

  @override
  State<AITaskGeneratorScreen> createState() => _AITaskGeneratorScreenState();
}

class _AITaskGeneratorScreenState extends State<AITaskGeneratorScreen> {
  final _requestController = TextEditingController();
  final _hoursController = TextEditingController();

  DateTime _targetDate = DateTime.now();
  bool _generating = false;
  bool _saving = false;
  String? _error;

  GeneratedTasksDraft? _draft;
  List<TaskModel> _editableTasks = [];
  Set<String> _selectedIds = {};

  static const List<String> _quickPrompts = [
    'Generate my study tasks for tomorrow',
    'I have 3 hours available today',
    'Create a revision checklist for this week',
    'Give me practical coding exercises for my current roadmap phase',
  ];

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppProvider>().studentProfile;
    _hoursController.text = (profile?.dailyAvailableHours ?? 2.0)
        .toStringAsFixed(1);
    if (widget.initialPrompt != null) {
      _requestController.text = widget.initialPrompt!;
    } else if (widget.initialPhase != null) {
      _requestController.text =
          'Break "${widget.initialPhase!.title}" into smaller actionable tasks';
    }
  }

  @override
  void dispose() {
    _requestController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _generate() async {
    final req = _requestController.text.trim();
    if (req.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task generation request.'),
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
      final taskProvider = context.read<TaskProvider>();
      final workflow = TaskWorkflow(context.read<AIService>());
      final hours = double.tryParse(_hoursController.text.trim());

      final ctx = AIContextManager.buildContextMap(
        profile: app.studentProfile,
        skills: app.skills,
        phases: app.phases,
        roadmapTitle: app.roadmapTitle,
        tasks: taskProvider.tasks,
        dailyStudyHoursOverride: hours,
      );

      final draft = await workflow.generateTasks(
        request: req,
        studentContext: ctx,
        targetDate: _targetDate,
        availableHours: hours,
        phase: widget.initialPhase,
      );

      if (!mounted) return;
      setState(() {
        _draft = draft;
        _editableTasks = List<TaskModel>.from(draft.tasks);
        _selectedIds = draft.tasks.map((t) => t.id).toSet();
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

  Future<void> _saveSelected() async {
    final selected = _editableTasks
        .where((t) => _selectedIds.contains(t.id))
        .toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one task to save.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final addedCount = await context.read<TaskProvider>().addTasks(selected);
      if (!mounted) return;
      final skipped = selected.length - addedCount;
      final msg = skipped > 0
          ? 'Saved $addedCount task(s) ($skipped duplicate(s) skipped).'
          : 'Saved $addedCount task(s) to your task list.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.pop(context, addedCount);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save tasks: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _draft == null ? 'AI Task Generator' : 'Review Generated Tasks',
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
              constraints: const BoxConstraints(maxWidth: 880),
              child: _draft == null ? _buildForm(theme) : _buildPreview(theme),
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
                        onPressed: _saving ? null : _saveSelected,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          'Save ${_selectedIds.length} Selected Task(s)',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildForm(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.initialPhase != null) ...[
                  Chip(
                    avatar: const Icon(Icons.layers_outlined, size: 16),
                    label: Text('Phase: ${widget.initialPhase!.title}'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _requestController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'What tasks should AI generate? *',
                    hintText: 'e.g. Generate my study tasks for tomorrow',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickPrompts.map((p) {
                    return ActionChip(
                      label: Text(p, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        setState(() => _requestController.text = p);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _hoursController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Available Hours',
                          prefixIcon: const Icon(Icons.schedule),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Start Date',
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            DateFormat('dd MMM yyyy').format(_targetDate),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                      _generating ? 'Generating Tasks...' : 'Generate Tasks',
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
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPreview(ThemeData theme) {
    final draft = _draft!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Chip(
                  avatar: Icon(Icons.preview_outlined, size: 16),
                  label: Text('PREVIEW — SELECT TASKS TO SAVE'),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(height: 8),
                Text(
                  draft.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (draft.summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(draft.summary, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ..._editableTasks.map((task) {
          final checked = _selectedIds.contains(task.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: checked,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _selectedIds.add(task.id);
                  } else {
                    _selectedIds.remove(task.id);
                  }
                });
              },
              title: Text(
                task.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(task.description),
                    ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${task.estimatedHours.toStringAsFixed(1)}h',
                        style: theme.textTheme.labelSmall,
                      ),
                      Text(
                        task.priority.label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: task.priority == TaskPriority.high
                              ? Colors.redAccent
                              : task.priority == TaskPriority.low
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                      if (task.dueDate != null)
                        Text(
                          'Due ${DateFormat('dd MMM').format(task.dueDate!)}',
                          style: theme.textTheme.labelSmall,
                        ),
                      if (task.relatedPhaseTitle != null)
                        Text(
                          task.relatedPhaseTitle!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
