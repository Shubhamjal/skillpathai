import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/ai/ai_config.dart';
import '../../../core/ai/ai_connection_manager.dart';
import '../../../core/ai/ai_service.dart';
import '../../../services/lm_studio_settings_service.dart';

class AISettingsSection extends StatefulWidget {
  const AISettingsSection({super.key});

  @override
  State<AISettingsSection> createState() => _AISettingsSectionState();
}

class _AISettingsSectionState extends State<AISettingsSection> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _modelController = TextEditingController();

  late LMStudioSettingsService _service;
  bool _initialized = false;

  bool _saving = false;
  bool _checkingServer = false;
  bool _checkingModel = false;
  bool _testingAI = false;

  LMStudioTestResult? _serverResult;
  LMStudioTestResult? _modelResult;
  LMStudioTestResult? _aiResult;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final aiService = context.read<AIService>();
      _service = LMStudioSettingsService(aiService);
      _urlController.text = _service.baseUrl;
      _modelController.text = _service.model;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  AIConfig _draftConfig() {
    return AIConfig(
      baseUrl: _urlController.text.trim(),
      model: _modelController.text.trim(),
    );
  }

  Future<bool> _saveConfig({bool showSnackbar = true}) async {
    if (!_formKey.currentState!.validate()) return false;

    setState(() => _saving = true);
    try {
      await _service.saveConfig(_draftConfig());
      if (!mounted) return false;
      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI configuration saved locally.')),
        );
      }
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save configuration: $e')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetDefaults() async {
    await _service.resetConfig();
    if (!mounted) return;
    setState(() {
      _urlController.text = AIConfig.defaultBaseUrl;
      _modelController.text = AIConfig.defaultModel;
      _serverResult = null;
      _modelResult = null;
      _aiResult = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI settings reset to defaults.')),
    );
  }

  Future<void> _checkServer() async {
    if (!await _saveConfig(showSnackbar: false)) return;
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
    if (!await _saveConfig(showSnackbar: false)) return;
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
    if (!await _saveConfig(showSnackbar: false)) return;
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
        return Theme.of(context).colorScheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final manager = context.watch<AIConnectionManager>();
    final statusColor = _statusColor(manager.status);
    final lastCheckedLabel = manager.lastChecked == null
        ? 'Never checked'
        : DateFormat('dd MMM yyyy, hh:mm:ss a').format(manager.lastChecked!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live Status Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        manager.status.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                    if (manager.responseTimeMs != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.speed, size: 16),
                        label: Text('${manager.responseTimeMs} ms'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _metaRow('Server URL', manager.serverUrl),
                const SizedBox(height: 6),
                _metaRow('Model', manager.modelName),
                const SizedBox(height: 6),
                _metaRow('Last check', lastCheckedLabel),
                if (manager.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      manager.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Editable Configuration Form
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LM Studio Server Configuration',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _urlController,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'Server Base URL *',
                      hintText: AIConfig.defaultBaseUrl,
                      prefixIcon: const Icon(Icons.dns_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      helperText: 'Example: http://192.168.56.1:1234/v1',
                    ),
                    validator: (value) {
                      final trimmed = (value ?? '').trim();
                      final uri = Uri.tryParse(trimmed);
                      if (uri == null ||
                          !(uri.scheme == 'http' || uri.scheme == 'https') ||
                          uri.host.isEmpty) {
                        return 'Enter a valid http:// or https:// URL';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.laptop_windows, size: 16),
                        label: const Text('Windows localhost'),
                        onPressed: () {
                          _urlController.text = 'http://127.0.0.1:1234/v1';
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.phone_android, size: 16),
                        label: const Text('Android Emulator'),
                        onPressed: () {
                          _urlController.text = 'http://10.0.2.2:1234/v1';
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.lan_outlined, size: 16),
                        label: const Text('LAN Default'),
                        onPressed: () {
                          _urlController.text = AIConfig.defaultBaseUrl;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _modelController,
                    decoration: InputDecoration(
                      labelText: 'Model Name *',
                      hintText: AIConfig.defaultModel,
                      prefixIcon: const Icon(Icons.memory_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter the loaded LM Studio model ID';
                      }
                      return null;
                    },
                  ),
                  if (manager.availableModels.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Detected models on server (tap to select):',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: manager.availableModels.map((id) {
                        final selected = _modelController.text.trim() == id;
                        return ChoiceChip(
                          label: Text(id, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _modelController.text = id);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: _saving ? null : _saveConfig,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Save Configuration'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _resetDefaults,
                        icon: const Icon(Icons.restore),
                        label: const Text('Reset Defaults'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Connection Diagnostics',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        _testCard(
          title: '1. Test Connection',
          description:
              'Verify that the LM Studio server is reachable and lists models.',
          icon: Icons.wifi_tethering,
          loading: _checkingServer,
          result: _serverResult,
          buttonLabel: 'Test Connection',
          onPressed: _checkServer,
        ),

        _testCard(
          title: '2. Check Model',
          description:
              'Verify that the configured model is loaded in LM Studio.',
          icon: Icons.model_training_outlined,
          loading: _checkingModel,
          result: _modelResult,
          buttonLabel: 'Check Model',
          onPressed: _checkModel,
        ),

        _testCard(
          title: '3. Test Text Generation',
          description: 'Send a generic prompt (no student data) to confirm live AI output.',
          icon: Icons.smart_toy_outlined,
          loading: _testingAI,
          result: _aiResult,
          buttonLabel: 'Test Generation',
          onPressed: _testAI,
        ),

        const SizedBox(height: 16),

        // Troubleshooting & Network Guide
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.help_outline),
            title: const Text(
              'Network Setup & Troubleshooting',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Windows, Android Emulator & Physical Device setup',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: const [
              _TroubleshootItem(
                title: 'LM Studio Server',
                body:
                    'Open LM Studio → Local Server tab → Load a model (e.g. '
                    'qwen/qwen3-vl-4b) → Enable "Serve on Local Network" / '
                    'CORS if needed → Click Start Server on port 1234.',
              ),
              _TroubleshootItem(
                title: 'Windows Desktop App',
                body:
                    'Use http://127.0.0.1:1234/v1 if running on the same laptop, '
                    'or your LAN/VirtualBox adapter IP (e.g. 192.168.56.1).',
              ),
              _TroubleshootItem(
                title: 'Android Emulator',
                body:
                    'Inside an Android emulator, "localhost" refers to the '
                    'emulator itself. Use http://10.0.2.2:1234/v1 to reach '
                    'your laptop.',
              ),
              _TroubleshootItem(
                title: 'Physical Android Device',
                body:
                    'Connect phone and laptop to the same Wi-Fi network. Run '
                    '`ipconfig` on Windows to find your Wi-Fi IPv4 address '
                    '(e.g. http://192.168.1.10:1234/v1) and allow port 1234 '
                    'through Windows Defender Firewall for private networks.',
              ),
              _TroubleshootItem(
                title: 'Security Note',
                body:
                    'Keep LM Studio bound to your local/private network only. '
                    'Never expose port 1234 directly to the public internet.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                    'Privacy: Diagnostic tests use generic prompts only. '
                    'Your student profile, roadmap, tasks, and personal data '
                    'stay on your device and are never sent to cloud services.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metaRow(String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _testCard({
    required String title,
    required String description,
    required IconData icon,
    required bool loading,
    required LMStudioTestResult? result,
    required String buttonLabel,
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
                      fontSize: 15,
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
                    result.success ? Icons.check_circle : Icons.error_outline,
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
                label: Text(loading ? 'Testing...' : buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TroubleshootItem extends StatelessWidget {
  final String title;
  final String body;

  const _TroubleshootItem({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: theme.textTheme.bodySmall?.copyWith(height: 1.4)),
        ],
      ),
    );
  }
}
