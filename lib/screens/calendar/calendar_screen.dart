import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/ai/ai_context_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/study_plan_model.dart';
import '../../models/task_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/study_plan_provider.dart';
import '../../providers/task_provider.dart';
import '../../workflows/study_plans/study_plan_workflow.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  bool _generating = false;
  StudyPlanModel? _draftPlan;

  Future<void> _generateWeeklyPlan() async {
    final app = context.read<AppProvider>();
    final taskProvider = context.read<TaskProvider>();
    final dailyHours = app.studentProfile?.dailyAvailableHours ?? 2.0;

    setState(() {
      _generating = true;
      _draftPlan = null;
    });

    try {
      final ctx = AIContextManager.buildContextMap(
        profile: app.studentProfile,
        skills: app.skills,
        phases: app.phases,
        roadmapTitle: app.roadmapTitle,
        tasks: taskProvider.tasks,
        dailyStudyHoursOverride: dailyHours,
      );

      final workflow = StudyPlanWorkflow(context.read<AIService>());
      final draft = await workflow.generateWeeklyPlan(
        studentContext: ctx,
        startDate: _selectedDay,
        dailyHours: dailyHours,
      );

      if (!mounted) return;
      setState(() => _draftPlan = draft);
      await _showPlanPreviewSheet(draft);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not generate study plan: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _showPlanPreviewSheet(StudyPlanModel draft) async {
    final approved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Chip(
                avatar: Icon(Icons.preview_outlined, size: 16),
                label: Text('AI WEEKLY PLAN PREVIEW — NOT SAVED'),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(height: 8),
              Text(
                draft.title,
                style: Theme.of(ctx).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (draft.description.isNotEmpty) Text(draft.description),
              const SizedBox(height: 6),
              Text(
                '${draft.sessions.length} sessions • '
                '${draft.totalPlannedHours.toStringAsFixed(1)} total hours',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const Divider(height: 20),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: draft.sessions.length,
                  itemBuilder: (_, idx) {
                    final s = draft.sessions[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        child: Text(
                          DateFormat('E').format(s.date).substring(0, 2),
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        s.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${DateFormat('dd MMM').format(s.date)} at ${s.startTime} '
                        '• ${s.durationHours.toStringAsFixed(1)}h'
                        '${s.topic.isNotEmpty ? '\n${s.topic}' : ''}',
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Discard'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Approve & Save Plan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (approved == true && mounted) {
      await context.read<StudyPlanProvider>().savePlan(draft);
      if (!mounted) return;
      setState(() => _draftPlan = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved weekly plan "${draft.title}".')),
      );
    }
  }

  Future<void> _addSessionDialog() async {
    final titleCtrl = TextEditingController();
    final topicCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '18:00');
    final durationCtrl = TextEditingController(text: '1.5');
    String priority = 'medium';

    final session = await showDialog<StudySessionModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDState) => AlertDialog(
          title: Text(
            'Schedule Study Session\n${DateFormat('dd MMM yyyy').format(_selectedDay)}',
            style: const TextStyle(fontSize: 17),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Session Title *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: topicCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Topic / Focus',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: timeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Start (HH:MM)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: durationCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Hours',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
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
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final dur = (double.tryParse(durationCtrl.text.trim()) ?? 1.0)
                    .clamp(0.5, 8.0);
                Navigator.pop(
                  ctx,
                  StudySessionModel(
                    id: 'ss_manual_${DateTime.now().microsecondsSinceEpoch}',
                    title: title,
                    topic: topicCtrl.text.trim(),
                    date: _selectedDay,
                    startTime: timeCtrl.text.trim().isEmpty
                        ? '18:00'
                        : timeCtrl.text.trim(),
                    durationHours: dur,
                    priority: priority,
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    topicCtrl.dispose();
    timeCtrl.dispose();
    durationCtrl.dispose();

    if (session == null || !mounted) return;
    final planProvider = context.read<StudyPlanProvider>();
    final active = planProvider.activePlan;
    if (active != null) {
      await planProvider.addSession(active.id, session);
    } else {
      final now = DateTime.now();
      await planProvider.savePlan(
        StudyPlanModel(
          id: 'sp_${now.microsecondsSinceEpoch}',
          title: 'My Study Schedule',
          startDate: _selectedDay,
          endDate: _selectedDay.add(const Duration(days: 6)),
          dailyHours:
              context.read<AppProvider>().studentProfile?.dailyAvailableHours ??
              2.0,
          sessions: [session],
          createdAt: now,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final planProvider = context.watch<StudyPlanProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final theme = Theme.of(context);

    final daySessions = planProvider.sessionsForDate(_selectedDay);
    final dayTasks = taskProvider.tasksForDate(_selectedDay);

    final dailyTarget =
        context.watch<AppProvider>().studentProfile?.dailyAvailableHours ?? 2.0;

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
                        'Study Planner & Calendar',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Daily target: ${dailyTarget.toStringAsFixed(1)}h • '
                        'Completed: ${planProvider.totalCompletedHours.toStringAsFixed(1)} / '
                        '${planProvider.totalPlannedHours.toStringAsFixed(1)}h',
                        style: TextStyle(color: theme.hintColor, fontSize: 13),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (_draftPlan != null)
                        OutlinedButton.icon(
                          onPressed: () => _showPlanPreviewSheet(_draftPlan!),
                          icon: const Icon(Icons.preview_outlined, size: 18),
                          label: const Text('Review Draft'),
                        ),
                      FilledButton.tonalIcon(
                        onPressed: _generating ? null : _generateWeeklyPlan,
                        icon: _generating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_awesome, size: 18),
                        label: Text(
                          _generating ? 'Planning...' : 'AI Weekly Plan',
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _addSessionDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Session'),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Calendar widget
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: TableCalendar<Object>(
                    firstDay: DateTime.utc(2024, 1, 1),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    eventLoader: (day) {
                      final items = <Object>[
                        ...planProvider.sessionsForDate(day),
                        ...taskProvider.tasksForDate(day),
                      ];
                      return items;
                    },
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                    },
                    onFormatChanged: (format) {
                      setState(() => _calendarFormat = format);
                    },
                    onPageChanged: (focused) => _focusedDay = focused,
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Text(
                'Schedule for ${DateFormat('EEEE, dd MMM yyyy').format(_selectedDay)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (daySessions.isEmpty && dayTasks.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No study sessions or tasks due on this date.\n'
                        'Tap "Add Session" or "AI Weekly Plan" to schedule your learning.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.hintColor),
                      ),
                    ),
                  ),
                ),

              if (daySessions.isNotEmpty) ...[
                Text(
                  'Study Sessions',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...daySessions.map(
                  (session) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: CheckboxListTile(
                      value: session.isCompleted,
                      activeColor: AppTheme.primary,
                      onChanged: (_) =>
                          planProvider.toggleSessionById(session.id),
                      title: Text(
                        session.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: session.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${session.startTime} • ${session.durationHours.toStringAsFixed(1)}h'
                        '${session.topic.isNotEmpty ? ' • ${session.topic}' : ''}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              if (dayTasks.isNotEmpty) ...[
                Text(
                  'Tasks Due',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...dayTasks.map(
                  (TaskModel task) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: CheckboxListTile(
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
                        '${task.priority.label} priority • '
                        '${task.estimatedHours.toStringAsFixed(1)}h',
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Active study plans summary
              if (planProvider.plans.isNotEmpty) ...[
                Text(
                  'Saved Study Plans',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...planProvider.plans.map(
                  (plan) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(
                        plan.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${plan.completedSessionsCount}/${plan.sessions.length} sessions done • '
                        '${DateFormat('dd MMM').format(plan.startDate)} – '
                        '${DateFormat('dd MMM').format(plan.endDate)}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Delete plan',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => planProvider.deletePlan(plan.id),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
