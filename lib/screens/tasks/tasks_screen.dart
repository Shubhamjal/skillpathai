import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/task_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/task_provider.dart';
import 'ai_task_generator_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _statusFilter = 'All';
  TaskPriority? _priorityFilter;
  DateTime? _dateFilter;

  static const List<String> _statusTabs = [
    'All',
    'Today',
    'Upcoming',
    'Pending',
    'Overdue',
    'Completed',
  ];

  Future<void> _openTaskEditor({TaskModel? existing}) async {
    final app = context.read<AppProvider>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final hoursCtrl = TextEditingController(
      text: (existing?.estimatedHours ?? 1.0).toStringAsFixed(1),
    );
    TaskPriority priority = existing?.priority ?? TaskPriority.medium;
    DateTime? dueDate = existing?.dueDate ?? DateTime.now();
    String? phaseTitle = existing?.relatedPhaseTitle;

    final phaseTitles = app.phases.map((p) => p.title).toList();
    if (phaseTitle != null && !phaseTitles.contains(phaseTitle)) {
      phaseTitles.add(phaseTitle);
    }

    final saved = await showDialog<TaskModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDState) => AlertDialog(
          title: Text(existing == null ? 'New Task' : 'Edit Task'),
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
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hoursCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Hours',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        initialValue: priority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        items: TaskPriority.values.map((p) {
                          return DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          );
                        }).toList(),
                        onChanged: (v) => setDState(
                          () => priority = v ?? TaskPriority.medium,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (phaseTitles.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String?>(
                      initialValue: phaseTitle,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Roadmap Phase (optional)',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...phaseTitles.map(
                          (title) => DropdownMenuItem<String?>(
                            value: title,
                            child: Text(title, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: (v) => setDState(() => phaseTitle = v),
                    ),
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(
                    dueDate == null
                        ? 'No due date'
                        : 'Due ${DateFormat('dd MMM yyyy').format(dueDate!)}',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: dCtx,
                        initialDate: dueDate ?? DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setDState(() => dueDate = picked);
                      }
                    },
                    child: const Text('Pick'),
                  ),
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
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final hours = (double.tryParse(hoursCtrl.text.trim()) ?? 1.0)
                    .clamp(0.25, 24.0);
                final model = existing != null
                    ? existing.copyWith(
                        title: title,
                        description: descCtrl.text.trim(),
                        estimatedHours: hours,
                        priority: priority,
                        dueDate: dueDate,
                        relatedPhaseTitle: phaseTitle,
                      )
                    : TaskModel(
                        id: 'tk_${DateTime.now().microsecondsSinceEpoch}',
                        title: title,
                        description: descCtrl.text.trim(),
                        estimatedHours: hours,
                        priority: priority,
                        dueDate: dueDate,
                        relatedPhaseTitle: phaseTitle,
                        createdAt: DateTime.now(),
                      );
                Navigator.pop(ctx, model);
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
    hoursCtrl.dispose();

    if (saved == null || !mounted) return;
    final provider = context.read<TaskProvider>();
    if (existing == null) {
      final ok = await provider.addTask(saved);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Task added.'
                : 'A task with the same title and due date already exists.',
          ),
        ),
      );
    } else {
      await provider.updateTask(saved);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Task updated.')));
    }
  }

  void _showTaskDetails(TaskModel task) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _priorityBadge(task.priority),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(task.description, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 16),
                    label: Text(
                      '${task.estimatedHours.toStringAsFixed(1)} hrs',
                    ),
                  ),
                  if (task.dueDate != null)
                    Chip(
                      avatar: const Icon(Icons.event, size: 16),
                      label: Text(
                        'Due ${DateFormat('dd MMM yyyy').format(task.dueDate!)}',
                      ),
                    ),
                  if (task.relatedPhaseTitle != null)
                    Chip(
                      avatar: const Icon(Icons.layers_outlined, size: 16),
                      label: Text(task.relatedPhaseTitle!),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openTaskEditor(existing: task);
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        context.read<TaskProvider>().toggleTaskCompletion(
                          task.id,
                        );
                        Navigator.pop(ctx);
                      },
                      icon: Icon(
                        task.isCompleted ? Icons.undo : Icons.check_circle,
                      ),
                      label: Text(
                        task.isCompleted ? 'Mark Pending' : 'Complete',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(TaskModel task) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Task?'),
            content: Text('Remove "${task.title}"?'),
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
      await context.read<TaskProvider>().deleteTask(task.id);
    }
  }

  Future<void> _pickDateFilter() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _dateFilter = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final theme = Theme.of(context);
    final filtered = taskProvider.filterTasks(
      status: _statusFilter,
      priority: _priorityFilter,
      date: _dateFilter,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tasks',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${taskProvider.completedCount} completed • '
                        '${taskProvider.pendingCount} pending • '
                        '${taskProvider.overdueTasks.length} overdue',
                        style: TextStyle(color: theme.hintColor, fontSize: 13),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AITaskGeneratorScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: const Text('AI Generate'),
                      ),
                      FilledButton.icon(
                        onPressed: () => _openTaskEditor(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Task'),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Status filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _statusTabs.map((tab) {
                    final selected = _statusFilter == tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tab),
                        selected: selected,
                        onSelected: (_) => setState(() => _statusFilter = tab),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // Priority & Date filters
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Priority:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  FilterChip(
                    label: const Text('All'),
                    selected: _priorityFilter == null,
                    onSelected: (_) => setState(() => _priorityFilter = null),
                  ),
                  ...TaskPriority.values.map(
                    (p) => FilterChip(
                      label: Text(p.label),
                      selected: _priorityFilter == p,
                      onSelected: (_) => setState(
                        () => _priorityFilter = _priorityFilter == p ? null : p,
                      ),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today, size: 15),
                    label: Text(
                      _dateFilter == null
                          ? 'Filter by date'
                          : DateFormat('dd MMM').format(_dateFilter!),
                    ),
                    onPressed: _pickDateFilter,
                  ),
                  if (_dateFilter != null)
                    TextButton(
                      onPressed: () => setState(() => _dateFilter = null),
                      child: const Text('Clear date'),
                    ),
                ],
              ),

              const SizedBox(height: 20),

              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.task_alt_outlined,
                            size: 46,
                            color: theme.hintColor,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No tasks match this view',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add a task manually or ask AI to break down your roadmap.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: theme.hintColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...filtered.map((task) => _taskCard(context, task)),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _taskCard(BuildContext context, TaskModel task) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showTaskDetails(task),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Checkbox(
                value: task.isCompleted,
                activeColor: AppTheme.primary,
                onChanged: (_) =>
                    context.read<TaskProvider>().toggleTaskCompletion(task.id),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted ? theme.hintColor : null,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _priorityBadge(task.priority),
                        Text(
                          '${task.estimatedHours.toStringAsFixed(1)}h',
                          style: theme.textTheme.labelSmall,
                        ),
                        if (task.dueDate != null)
                          Text(
                            '${overdue ? "Overdue • " : ""}${DateFormat('dd MMM').format(task.dueDate!)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: overdue
                                  ? Colors.redAccent
                                  : theme.hintColor,
                              fontWeight: overdue
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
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
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined, size: 19),
                onPressed: () => _openTaskEditor(existing: task),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline, size: 19),
                onPressed: () => _confirmDelete(task),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priorityBadge(TaskPriority priority) {
    final color = priority == TaskPriority.high
        ? Colors.redAccent
        : priority == TaskPriority.low
        ? Colors.green
        : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
