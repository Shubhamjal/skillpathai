import 'package:flutter/material.dart';

import '../../../services/lm_studio_settings_service.dart';

class AISettingsSection extends StatefulWidget {
  const AISettingsSection({super.key});

  @override
  State<AISettingsSection> createState() => _AISettingsSectionState();
}

class _AISettingsSectionState extends State<AISettingsSection> {
  late final LMStudioSettingsService _service;

  bool _checkingServer = false;
  bool _checkingModel = false;
  bool _testingAI = false;

  LMStudioTestResult? _serverResult;
  LMStudioTestResult? _modelResult;
  LMStudioTestResult? _aiResult;

  @override
  void initState() {
    super.initState();
    _service = LMStudioSettingsService();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _checkServer() async {
    setState(() {
      _checkingServer = true;
      _serverResult = null;
    });

    final result = await _service.checkServer();

    if (!mounted) return;

    setState(() {
      _serverResult = result;
      _checkingServer = false;
    });
  }

  Future<void> _checkModel() async {
    setState(() {
      _checkingModel = true;
      _modelResult = null;
    });

    final result = await _service.checkModel();

    if (!mounted) return;

    setState(() {
      _modelResult = result;
      _checkingModel = false;
    });
  }

  Future<void> _testAI() async {
    setState(() {
      _testingAI = true;
      _aiResult = null;
    });

    final result = await _service.testGeneration();

    if (!mounted) return;

    setState(() {
      _aiResult = result;
      _testingAI = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoCard(
          icon: Icons.dns_outlined,
          title: 'LM Studio Server',
          value: _service.baseUrl,
        ),

        const SizedBox(height: 16),

        _infoCard(
          icon: Icons.memory_outlined,
          title: 'Configured AI Model',
          value: _service.model,
        ),

        const SizedBox(height: 24),

        Text(
          'Connection Diagnostics',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        _testCard(
          title: 'Server Connection',
          description: 'Check whether the LM Studio server is reachable.',
          icon: Icons.wifi_tethering,
          loading: _checkingServer,
          result: _serverResult,
          onPressed: _checkServer,
        ),

        _testCard(
          title: 'Model Availability',
          description: 'Verify that the configured model is available.',
          icon: Icons.model_training_outlined,
          loading: _checkingModel,
          result: _modelResult,
          onPressed: _checkModel,
        ),

        _testCard(
          title: 'AI Generation Test',
          description: 'Send a generic test prompt and verify AI output.',
          icon: Icons.smart_toy_outlined,
          loading: _testingAI,
          result: _aiResult,
          onPressed: _testAI,
        ),

        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.privacy_tip_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Privacy: These diagnostic tests use generic prompts. '
                        'Your student profile, roadmap and personal information '
                        'are not included.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: SelectableText(value),
      ),
    );
  }

  Widget _testCard({
    required String title,
    required String description,
    required IconData icon,
    required bool loading,
    required LMStudioTestResult? result,
    required VoidCallback onPressed,
  }) {
    final color = result == null
        ? Theme.of(context).colorScheme.outline
        : result.success
        ? Colors.green
        : Theme.of(context).colorScheme.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (loading)
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (result != null)
                  Icon(
                    result.success
                        ? Icons.check_circle
                        : Icons.error_outline,
                    color: color,
                  ),
              ],
            ),

            const SizedBox(height: 8),

            Text(description),

            if (result != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.success ? 'SUCCESS' : 'FAILED',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    SelectableText(result.message),
                    if (result.responseTimeMs != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Response time: ${result.responseTimeMs} ms',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: loading ? null : onPressed,
                icon: const Icon(Icons.play_arrow),
                label: Text(loading ? 'Testing...' : 'Run Test'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}