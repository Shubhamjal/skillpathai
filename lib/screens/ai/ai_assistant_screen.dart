import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_connection_manager.dart';
import '../../core/ai/ai_context_manager.dart';
import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../models/ai_conversation_model.dart';
import '../../models/ai_message_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/ai/ai_chat_input.dart';
import '../../widgets/ai/ai_message_bubble.dart';
import '../roadmap/ai_roadmap_screen.dart';
import '../tasks/ai_task_generator_screen.dart';

class AIAssistantScreen extends StatefulWidget {
  final bool embedded;
  final VoidCallback? onOpenAISettings;

  const AIAssistantScreen({
    super.key,
    this.embedded = false,
    this.onOpenAISettings,
  });

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final ScrollController _scrollController = ScrollController();

  List<AIConversationModel> _conversations = [];
  String? _activeConversationId;
  AITaskType _selectedTask = AITaskType.general;

  bool _isLoading = false;
  bool _initialized = false;
  String? _errorMessage;

  late AIService _aiService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    _aiService = context.read<AIService>();
    _conversations = _aiService.loadConversations();

    if (_conversations.isNotEmpty) {
      _activateConversation(_conversations.first, rebuild: false);
    } else {
      _createConversation(rebuild: false);
    }

    // Trigger a live check without blocking first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkConnection();
    });
  }

  AIConversationModel? get _activeConversation {
    if (_activeConversationId == null) return null;
    for (final c in _conversations) {
      if (c.id == _activeConversationId) return c;
    }
    return null;
  }

  void _activateConversation(
    AIConversationModel conversation, {
    bool rebuild = true,
  }) {
    _activeConversationId = conversation.id;
    _aiService.restoreConversationMessages(conversation.messages);
    _errorMessage = null;
    if (rebuild && mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  void _createConversation({bool rebuild = true}) {
    final now = DateTime.now();
    final welcome = AIMessageModel(
      id: 'msg_${now.microsecondsSinceEpoch}',
      role: AIMessageRole.assistant,
      timestamp: now,
      content:
          'Hello! I am SkillPathAI, your personal learning and career assistant.\n\n'
          'I automatically know your student profile, skills, roadmap progress, '
          'and tasks. Ask me anything about:\n'
          '• Career guidance & skill gaps\n'
          '• Learning roadmaps & study plans\n'
          '• Project recommendations\n'
          '• Progress analysis & next steps',
    );
    final conv = AIConversationModel(
      id: 'conv_${now.microsecondsSinceEpoch}',
      title: 'New Conversation',
      messages: [welcome],
      createdAt: now,
      updatedAt: now,
    );
    _conversations.insert(0, conv);
    _activeConversationId = conv.id;
    _aiService.startNewConversation();
    _errorMessage = null;
    if (rebuild && mounted) setState(() {});
  }

  Future<void> _persistConversations() async {
    try {
      await _aiService.saveConversations(_conversations);
    } catch (_) {
      // Persistence failure should not crash active chat UI.
    }
  }

  Future<void> _checkConnection() async {
    await context.read<AIConnectionManager>().checkServer();
  }

  Map<String, dynamic> _buildStudentContext() {
    final app = context.read<AppProvider>();
    final taskProvider = context.read<TaskProvider>();
    return AIContextManager.buildContextMap(
      profile: app.studentProfile,
      skills: app.skills,
      phases: app.phases,
      roadmapTitle: app.roadmapTitle,
      tasks: taskProvider.tasks,
    );
  }

  Future<void> _sendMessage(String text) async {
    if (_isLoading) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final active = _activeConversation;
    if (active == null) return;

    final now = DateTime.now();
    final userMsg = AIMessageModel(
      id: 'msg_u_${now.microsecondsSinceEpoch}',
      role: AIMessageRole.user,
      content: trimmed,
      timestamp: now,
    );

    final updatedTitle = active.title == 'New Conversation'
        ? (trimmed.length > 40 ? '${trimmed.substring(0, 40)}...' : trimmed)
        : active.title;

    final withUser = active.copyWith(
      title: updatedTitle,
      messages: [...active.messages, userMsg],
      updatedAt: now,
    );

    setState(() {
      _replaceConversation(withUser);
      _isLoading = true;
      _errorMessage = null;
    });
    _scrollToBottom();

    try {
      final reply = await _aiService.sendMessage(
        trimmed,
        task: _selectedTask,
        studentContext: _buildStudentContext(),
      );

      if (!mounted) return;
      final replyTime = DateTime.now();
      final assistantMsg = AIMessageModel(
        id: 'msg_a_${replyTime.microsecondsSinceEpoch}',
        role: AIMessageRole.assistant,
        content: reply,
        timestamp: replyTime,
      );

      final current = _activeConversation ?? withUser;
      final withReply = current.copyWith(
        messages: [...current.messages, assistantMsg],
        updatedAt: replyTime,
      );

      setState(() {
        _replaceConversation(withReply);
      });
      await _persistConversations();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
      await _persistConversations();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  void _replaceConversation(AIConversationModel updated) {
    final idx = _conversations.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      _conversations[idx] = updated;
    } else {
      _conversations.insert(0, updated);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _confirmClearConversation() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Clear Conversation?'),
            content: const Text('Remove all messages from this conversation?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Clear'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    final activeId = _activeConversationId;
    setState(() {
      _conversations.removeWhere((c) => c.id == activeId);
      _createConversation(rebuild: false);
    });
    await _persistConversations();
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Conversation History',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _createConversation();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('New'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (_conversations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No saved conversations yet.'),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _conversations.length,
                        itemBuilder: (_, index) {
                          final conv = _conversations[index];
                          final isSelected = conv.id == _activeConversationId;
                          return ListTile(
                            selected: isSelected,
                            leading: Icon(
                              isSelected
                                  ? Icons.chat_bubble
                                  : Icons.chat_bubble_outline,
                            ),
                            title: Text(
                              conv.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${conv.messageCount} messages • '
                              '${DateFormat('dd MMM, hh:mm a').format(conv.updatedAt)}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () async {
                                setState(() {
                                  _conversations.removeWhere(
                                    (c) => c.id == conv.id,
                                  );
                                  if (_activeConversationId == conv.id) {
                                    if (_conversations.isNotEmpty) {
                                      _activateConversation(
                                        _conversations.first,
                                        rebuild: false,
                                      );
                                    } else {
                                      _createConversation(rebuild: false);
                                    }
                                  }
                                });
                                setSheetState(() {});
                                await _persistConversations();
                              },
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              _activateConversation(conv);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _statusColor(AIConnectionStatus status) {
    switch (status) {
      case AIConnectionStatus.connected:
        return Colors.green;
      case AIConnectionStatus.connecting:
        return Colors.orange;
      case AIConnectionStatus.modelUnavailable:
        return Colors.amber.shade700;
      case AIConnectionStatus.generationFailed:
      case AIConnectionStatus.disconnected:
        return Colors.redAccent;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final manager = context.watch<AIConnectionManager>();
    final messages = _activeConversation?.messages ?? const [];
    final statusColor = _statusColor(manager.status);

    final body = Column(
      children: [
        // Compact header toolbar for connection status & quick AI workflows
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: theme.dividerColor.withValues(alpha: 0.25),
              ),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: widget.onOpenAISettings ?? _checkConnection,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '${manager.status.label} • ${manager.modelName}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Check connection',
                    onPressed: _checkConnection,
                    icon: const Icon(Icons.refresh, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'Conversation history',
                    onPressed: _showHistorySheet,
                    icon: const Icon(Icons.history, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'New conversation',
                    onPressed: _isLoading ? null : () => _createConversation(),
                    icon: const Icon(Icons.add_comment_outlined, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'Clear conversation',
                    onPressed: _isLoading ? null : _confirmClearConversation,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),

        // Task focus chips
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            children: [
              _modeChip(AITaskType.general, 'General'),
              _modeChip(AITaskType.careerGuidance, 'Career'),
              _modeChip(AITaskType.skillGapAnalysis, 'Skill Gap'),
              _modeChip(AITaskType.learningRoadmap, 'Roadmap Help'),
              _modeChip(AITaskType.studyPlanning, 'Study Plan'),
              _modeChip(AITaskType.progressAnalysis, 'Progress'),
              _modeChip(AITaskType.projectRecommendation, 'Projects'),
            ],
          ),
        ),

        // Messages list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            itemCount: messages.length + (_isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == messages.length) {
                return const _TypingIndicator();
              }
              final message = messages[index];
              return AIMessageBubble(
                message: message.content,
                isUser: message.isUser,
                timestamp: TimeOfDay.fromDateTime(message.timestamp)
                    .format(context),
              );
            },
          ),
        ),

        if (messages.length <= 1 && !_isLoading) _buildSuggestions(theme),

        if (_errorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: theme.colorScheme.errorContainer,
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: theme.colorScheme.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                if (widget.onOpenAISettings != null)
                  TextButton(
                    onPressed: widget.onOpenAISettings,
                    child: const Text('Settings'),
                  ),
                IconButton(
                  onPressed: _checkConnection,
                  icon: const Icon(Icons.refresh, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

        AIChatInput(onSend: _sendMessage, isLoading: _isLoading),
      ],
    );

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('SkillPath AI Assistant')),
      body: body,
    );
  }

  Widget _modeChip(AITaskType mode, String label) {
    final selected = _selectedTask == mode;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => setState(() => _selectedTask = mode),
      ),
    );
  }

  Widget _buildSuggestions(ThemeData theme) {
    final suggestions = [
      'Analyze my current skills and gaps',
      'Explain my current roadmap next steps',
      'Suggest 2 portfolio projects for me',
      'Analyze my learning progress so far',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AIRoadmapScreen()),
                  );
                },
                icon: const Icon(Icons.route_outlined, size: 18),
                label: const Text('Generate Roadmap'),
              ),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AITaskGeneratorScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_task_outlined, size: 18),
                label: const Text('Generate Study Tasks'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'TRY ASKING',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((s) {
              return ActionChip(
                label: Text(s, style: const TextStyle(fontSize: 12)),
                onPressed: _isLoading ? null : () => _sendMessage(s),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(
              Icons.auto_awesome,
              size: 17,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text('SkillPath AI is thinking...', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
