import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  /// 0 = Same Laptop, 1 = Second Laptop, 2 = Android Phone / Emulator
  int _selectedGuideCase = 1;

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

    final draft = _draftConfig();
    final normalized = draft.normalizedBaseUrl;
    final cleanConfig = draft.copyWith(baseUrl: normalized);

    setState(() {
      _saving = true;
      if (_urlController.text.trim() != normalized) {
        _urlController.text = normalized;
      }
    });

    try {
      await _service.saveConfig(cleanConfig);
      if (!mounted) return false;
      if (showSnackbar) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Saved AI URL: $normalized')));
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

  Future<void> _copyText(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label'),
        duration: const Duration(seconds: 2),
      ),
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

    final draft = _draftConfig();
    final showVirtualBoxWarning = draft.isLikelyVirtualBoxAdapter;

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
                _metaRow('Chat API', manager.config.chatEndpoint),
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
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Warning when VirtualBox IP (192.168.56.1) is entered
        if (showVirtualBoxWarning)
          Card(
            color: Colors.amber.withValues(alpha: 0.14),
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber.shade900,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '192.168.56.1 usually fails across laptops and phones!',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'LM Studio often displays 192.168.56.1 because of '
                          'VirtualBox. From a second laptop or Android phone, '
                          'use your LM Studio laptop\'s Wi-Fi IPv4 address '
                          '(run ipconfig and check "Wireless LAN adapter Wi-Fi").',
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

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
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Server Base URL *',
                      hintText: 'http://192.168.1.10:1234/v1',
                      prefixIcon: const Icon(Icons.dns_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      helperText:
                          'Must end with /v1 (auto-added on Save if omitted)',
                    ),
                    validator: (value) {
                      final candidate = AIConfig(baseUrl: (value ?? '').trim());
                      if (!candidate.hasValidUrl) {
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
                        label: const Text('Same Laptop (127.0.0.1)'),
                        onPressed: () {
                          setState(() {
                            _urlController.text = 'http://127.0.0.1:1234/v1';
                            _selectedGuideCase = 0;
                          });
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.devices, size: 16),
                        label: const Text('2nd Laptop Template'),
                        onPressed: () {
                          setState(() {
                            _urlController.text = 'http://192.168.1.10:1234/v1';
                            _selectedGuideCase = 1;
                          });
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.phone_android, size: 16),
                        label: const Text('Android Emulator (10.0.2.2)'),
                        onPressed: () {
                          setState(() {
                            _urlController.text = 'http://10.0.2.2:1234/v1';
                            _selectedGuideCase = 2;
                          });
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

        const SizedBox(height: 20),

        // INTERACTIVE 3-CASE CONNECTION HELP GUIDE
        _buildConnectionHelpGuide(theme),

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
                    'Privacy & Security: Diagnostic tests use generic prompts '
                    'only. Keep LM Studio on your private local Wi-Fi network '
                    '— never expose port 1234 directly to the public internet.',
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

  Widget _buildConnectionHelpGuide(ThemeData theme) {
    final currentModel = _modelController.text.trim().isNotEmpty
        ? _modelController.text.trim()
        : AIConfig.defaultModel;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Step-by-Step Connection Help Guide',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Choose how you are running LM Studio and SkillPathAI:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.laptop, size: 16),
                  label: const Text('Case 1: Same Laptop'),
                  selected: _selectedGuideCase == 0,
                  onSelected: (_) => setState(() => _selectedGuideCase = 0),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.devices, size: 16),
                  label: const Text('Case 2: Two Laptops'),
                  selected: _selectedGuideCase == 1,
                  onSelected: (_) => setState(() => _selectedGuideCase = 1),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.phone_android, size: 16),
                  label: const Text('Case 3: Android Phone'),
                  selected: _selectedGuideCase == 2,
                  onSelected: (_) => setState(() => _selectedGuideCase = 2),
                ),
              ],
            ),
            const Divider(height: 26),
            if (_selectedGuideCase == 0)
              _buildSameLaptopGuide(theme, currentModel)
            else if (_selectedGuideCase == 1)
              _buildTwoLaptopsGuide(theme, currentModel)
            else
              _buildPhoneGuide(theme, currentModel),
            const Divider(height: 26),
            Text(
              'Important: /api/v1/chat vs /v1/chat/completions',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'LM Studio supports both its native API (/api/v1/chat) and the '
              'OpenAI-compatible API (/v1/chat/completions). SkillPathAI uses '
              'the OpenAI-compatible API, so your Server Base URL must end '
              'with /v1 (never leave off /v1).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSameLaptopGuide(ThemeData theme, String model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _guideStep(
          '1',
          'Start LM Studio Local Server',
          'Open LM Studio → Developer / Local Server tab → Load "$model" → '
              'Click Start Server (port 1234).',
        ),
        _guideStep(
          '2',
          'Use Localhost URL in SkillPathAI',
          'Because both apps run on the same machine, use 127.0.0.1 instead '
              'of 192.168.56.1.',
        ),
        _commandBox(
          theme,
          label: 'Server Base URL',
          command: 'http://127.0.0.1:1234/v1',
        ),
        _guideStep(
          '3',
          'Verify in Command Prompt (optional)',
          'Test that LM Studio responds on the OpenAI-compatible endpoint:',
        ),
        _commandBox(
          theme,
          label: 'Check models command',
          command: 'curl http://127.0.0.1:1234/v1/models',
        ),
      ],
    );
  }

  Widget _buildTwoLaptopsGuide(ThemeData theme, String model) {
    const fwCommand =
        'New-NetFirewallRule -DisplayName "LM Studio Port 1234" '
        '-Direction Inbound -LocalPort 1234 -Protocol TCP -Action Allow';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _guideStep(
          '1',
          'Connect both laptops to the same Wi-Fi',
          'Make sure the LM Studio laptop (host) and the SkillPathAI laptop '
              '(client) are on the same Wi-Fi network (or mobile hotspot). '
              'Turn off VPNs during testing.',
        ),
        _guideStep(
          '2',
          'Enable Local Network Serving in LM Studio',
          'On the LM Studio laptop → Developer / Server Settings → turn ON '
              '"Serve on Local Network" → load "$model" → restart the server '
              'on port 1234.',
        ),
        _guideStep(
          '3',
          'Find the REAL Wi-Fi IP (NOT 192.168.56.1)',
          'On the LM Studio laptop, open Command Prompt and run:',
        ),
        _commandBox(theme, label: 'Find Wi-Fi IPv4', command: 'ipconfig'),
        Text(
          'Look under "Wireless LAN adapter Wi-Fi" → "IPv4 Address" '
          '(example: 192.168.1.15 or 192.168.43.10). Ignore VirtualBox / '
          'Ethernet adapter 192.168.56.1.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.hintColor,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        _guideStep(
          '4',
          'Allow Port 1234 in Windows Firewall',
          'On the LM Studio laptop, open PowerShell as Administrator and run:',
        ),
        _commandBox(
          theme,
          label: 'Windows Firewall rule (Run PowerShell as Admin)',
          command: fwCommand,
        ),
        _guideStep(
          '5',
          'Test from the SECOND laptop before opening the app',
          'Replace <WIFI_IP> with the IPv4 from step 3. You should see JSON '
              'listing "$model":',
        ),
        _commandBox(
          theme,
          label: 'Test from second laptop',
          command: 'curl http://<WIFI_IP>:1234/v1/models',
        ),
        _guideStep(
          '6',
          'Enter URL in SkillPathAI and tap Test Connection',
          'Enter http://<WIFI_IP>:1234/v1 above, save, and run steps 1 → 2 → 3.',
        ),
      ],
    );
  }

  Widget _buildPhoneGuide(ThemeData theme, String model) {
    const fwCommand =
        'New-NetFirewallRule -DisplayName "LM Studio Port 1234" '
        '-Direction Inbound -LocalPort 1234 -Protocol TCP -Action Allow';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _guideStep(
          '1',
          'Android Emulator vs Physical Phone',
          '• Android Emulator: use http://10.0.2.2:1234/v1 (special alias to '
              'your laptop\'s localhost).\n'
              '• Physical Android Phone: follow steps 2–6 below.',
        ),
        _guideStep(
          '2',
          'Same Wi-Fi / Hotspot (no Guest Wi-Fi)',
          'Connect your phone and the LM Studio laptop to the exact same '
              'Wi-Fi network. Avoid college/office Guest Wi-Fi (they often block '
              'phone-to-laptop traffic via AP Isolation). A phone hotspot works '
              'great as a quick test!',
        ),
        _guideStep(
          '3',
          'Turn ON "Serve on Local Network" in LM Studio',
          'In LM Studio → Developer / Local Server Settings → enable "Serve '
              'on Local Network" → load "$model" → restart the server.',
        ),
        _guideStep(
          '4',
          'Get the laptop\'s Wi-Fi IPv4 (NOT 192.168.56.1)',
          'On the LM Studio laptop run ipconfig and copy the IPv4 Address '
              'under "Wireless LAN adapter Wi-Fi" (e.g. 192.168.1.15).',
        ),
        _commandBox(theme, label: 'Find Wi-Fi IPv4', command: 'ipconfig'),
        _guideStep(
          '5',
          'Allow Port 1234 through Windows Firewall',
          'On the LM Studio laptop, open PowerShell as Administrator and run:',
        ),
        _commandBox(
          theme,
          label: 'Windows Firewall rule (Run PowerShell as Admin)',
          command: fwCommand,
        ),
        _guideStep(
          '6',
          'Verify in your PHONE browser first!',
          'Open Chrome on your phone and visit http://<WIFI_IP>:1234/v1/models '
              '(if your phone has mobile data or a VPN on, temporarily turn it '
              'off). Once JSON appears in Chrome, paste http://<WIFI_IP>:1234/v1 '
              'above and tap Test Connection!',
        ),
        _commandBox(
          theme,
          label: 'URL to open in phone browser',
          command: 'http://<WIFI_IP>:1234/v1/models',
        ),
      ],
    );
  }

  Widget _guideStep(String number, String title, String body) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _commandBox(
    ThemeData theme, {
    required String label,
    required String command,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  command,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy',
            icon: const Icon(Icons.copy, size: 18),
            onPressed: () => _copyText(command, label),
          ),
        ],
      ),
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
                    SelectableText(
                      result.message,
                      style: const TextStyle(height: 1.4),
                    ),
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
