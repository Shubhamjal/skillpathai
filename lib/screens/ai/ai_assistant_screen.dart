import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../providers/app_provider.dart';
import '../../widgets/ai/ai_message_bubble.dart';
import '../../widgets/ai/ai_chat_input.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];

  bool _isLoading = false;
  bool _isConnected = false;
  String? _errorMessage;

  AIService? _aiService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _aiService ??= context.read<AIService>();

    if (_messages.isEmpty) {
      _messages.add({
        'role': 'assistant',
        'content':
        'Hello! I am SkillPath AI, your personal learning and career assistant.\n\n'
            'I can help you with:\n'
            '• Learning roadmaps\n'
            '• Career guidance\n'
            '• Skill improvement\n'
            '• Study planning\n'
            '• Project recommendations\n\n'
            'What would you like to work on today?',
      });

      _checkConnection();
    }
  }

  Future<void> _checkConnection() async {
    try {
      final connected = await _aiService!.isConnected();

      if (!mounted) return;

      setState(() {
        _isConnected = connected;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isConnected = false;
      });
    }
  }

  Map<String, dynamic> _buildStudentContext() {
    final provider = context.read<AppProvider>();

    final profile = provider.studentProfile;

    return {
      'student_profile': profile?.toJson() ?? {},
      'skills': provider.skills.map((skill) => skill.toJson()).toList(),
      'roadmap': provider.phases.map((phase) => phase.toJson()).toList(),
      'statistics': {
        'total_skills': provider.totalSkills,
        'average_skill_progress': provider.averageSkillProgress,
        'strong_skills': provider.strongSkills,
        'total_tasks': provider.totalTasks,
        'completed_tasks': provider.completedTasks,
        'overall_progress': provider.overallProgress,
      },
    };
  }

  Future<void> _sendMessage(String message) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;

      _messages.add({
        'role': 'user',
        'content': message,
        'time': DateTime.now(),
      });
    });

    _scrollToBottom();

    try {
      final response = await _aiService!.sendMessage(
        message,
        task: AITaskType.general,
        studentContext: _buildStudentContext(),
      );

      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': response,
          'time': DateTime.now(),
        });

        _isConnected = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isConnected = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _startNewConversation() {
    _aiService!.startNewConversation();

    setState(() {
      _messages.clear();
      _errorMessage = null;

      _messages.add({
        'role': 'assistant',
        'content':
        'New conversation started!\n\nWhat would you like to learn or work on?',
      });
    });
  }

  void _sendSuggestion(String message) {
    _sendMessage(message);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.auto_awesome,
                color: theme.colorScheme.primary,
              ),
            ),

            const SizedBox(width: 11),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SkillPath AI',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isConnected ? Colors.green : Colors.orange,
                      ),
                    ),

                    const SizedBox(width: 6),

                    Text(
                      _isConnected
                          ? 'Local AI connected'
                          : 'Checking AI connection...',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New conversation',
            onPressed: _isLoading ? null : _startNewConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(
                top: 12,
                bottom: 20,
              ),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const _TypingIndicator();
                }

                final message = _messages[index];

                final time = message['time'] as DateTime?;

                return AIMessageBubble(
                  message: message['content'] as String,
                  isUser: message['role'] == 'user',
                  timestamp: time == null
                      ? null
                      : TimeOfDay.fromDateTime(time).format(context),
                );
              },
            ),
          ),

          if (_messages.length <= 1 && !_isLoading)
            _buildSuggestions(theme),

          if (_errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: theme.colorScheme.errorContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _checkConnection,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),

          AIChatInput(
            onSend: _sendMessage,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(ThemeData theme) {
    final suggestions = [
      'Create a learning roadmap for me',
      'Analyze my current skills',
      'Help me plan my daily studies',
      'Suggest projects for my career',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRY ASKING',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              return ActionChip(
                label: Text(suggestion),
                onPressed: _isLoading
                    ? null
                    : () => _sendSuggestion(suggestion),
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
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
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
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),

          const SizedBox(width: 12),

          Text(
            'AI is thinking...',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
