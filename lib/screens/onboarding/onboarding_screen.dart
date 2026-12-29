import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/student_profile_model.dart';
import '../../navigation/app_shell.dart';
import '../../providers/app_provider.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isEditing;

  const OnboardingScreen({
    super.key,
    required this.onThemeToggle,
    this.isEditing = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();

  // PERSONAL INFORMATION
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _dateOfBirth;

  // EDUCATION INFORMATION
  final _collegeController = TextEditingController();
  final _degreeController = TextEditingController();
  final _branchController = TextEditingController();
  final _semesterController = TextEditingController();
  final _graduationYearController = TextEditingController();

  // CAREER INFORMATION
  final _careerGoalController = TextEditingController();
  final _jobRoleController = TextEditingController();
  final _domainController = TextEditingController();
  final _companiesController = TextEditingController();

  // TECHNICAL INFORMATION (multi-select chips + custom add)
  final Set<String> _languages = {};
  final Set<String> _frameworks = {};
  final Set<String> _tools = {};
  final Map<String, String> _skillLevels = {};
  final _customLangController = TextEditingController();
  final _customFrameworkController = TextEditingController();
  final _customToolController = TextEditingController();

  // LEARNING INFORMATION
  final _dailyHoursController = TextEditingController();
  String? _learningPreference;

  // GOALS
  final _shortTermGoalsController = TextEditingController();
  final _longTermGoalsController = TextEditingController();

  // PREFERENCES
  String? _preferredLanguage;
  String? _aiResponseStyle;

  bool _loadedExisting = false;
  bool _isSaving = false;

  static const List<String> _suggestedLanguages = [
    'Python',
    'Java',
    'Kotlin',
    'Dart',
    'C++',
    'C',
    'JavaScript',
    'TypeScript',
    'SQL',
    'Go',
  ];

  static const List<String> _suggestedFrameworks = [
    'Flutter',
    'React',
    'Android SDK',
    'Jetpack Compose',
    'Node.js',
    'Django',
    'Spring Boot',
    'FastAPI',
    'PyTorch',
    'TensorFlow',
  ];

  static const List<String> _suggestedTools = [
    'Git',
    'GitHub',
    'VS Code',
    'Android Studio',
    'Docker',
    'Postman',
    'Linux',
    'Figma',
    'SQLite',
  ];

  static const List<String> _suggestedDomains = [
    'Mobile Development',
    'Web Development',
    'AI & Machine Learning',
    'Backend Engineering',
    'Data Science',
    'Cloud & DevOps',
    'Cybersecurity',
    'Competitive Programming / DSA',
  ];

  static const List<String> _learningStyles = [
    'Video Tutorials',
    'Reading Documentation',
    'Practical Projects',
    'Interactive Exercises',
    'Mixed Learning',
  ];

  static const List<String> _languagesList = ['English', 'Hindi', 'Punjabi'];

  static const List<String> _aiStyles = [
    'Simple and Beginner Friendly',
    'Detailed and Technical',
    'Short and Direct',
    'Step-by-Step Explanations',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedExisting) return;
    _loadedExisting = true;

    final existing = context.read<AppProvider>().studentProfile;
    if (existing != null) {
      _nameController.text = existing.name;
      _ageController.text = existing.age?.toString() ?? '';
      _dateOfBirth = existing.dateOfBirth;
      _locationController.text = existing.location ?? '';

      _collegeController.text = existing.college ?? '';
      _degreeController.text = existing.degree ?? '';
      _branchController.text = existing.branch ?? '';
      _semesterController.text = existing.semester ?? '';
      _graduationYearController.text =
          existing.graduationYear?.toString() ?? '';

      _careerGoalController.text = existing.careerGoal ?? '';
      _jobRoleController.text = existing.preferredJobRole ?? '';
      _domainController.text = existing.preferredDomain ?? '';
      _companiesController.text = existing.targetCompanies.join(', ');

      _languages.addAll(existing.programmingLanguages);
      _frameworks.addAll(existing.frameworks);
      _tools.addAll(existing.tools);
      _skillLevels.addAll(existing.skillLevels);

      _dailyHoursController.text =
          existing.dailyAvailableHours?.toString() ?? '';
      _learningPreference =
          _learningStyles.contains(existing.learningPreference)
          ? existing.learningPreference
          : null;

      _shortTermGoalsController.text = existing.shortTermGoals.join(', ');
      _longTermGoalsController.text = existing.longTermGoals.join(', ');

      _preferredLanguage = _languagesList.contains(existing.preferredLanguage)
          ? existing.preferredLanguage
          : null;
      _aiResponseStyle = _aiStyles.contains(existing.aiResponseStyle)
          ? existing.aiResponseStyle
          : null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _branchController.dispose();
    _semesterController.dispose();
    _graduationYearController.dispose();
    _careerGoalController.dispose();
    _jobRoleController.dispose();
    _domainController.dispose();
    _companiesController.dispose();
    _customLangController.dispose();
    _customFrameworkController.dispose();
    _customToolController.dispose();
    _dailyHoursController.dispose();
    _shortTermGoalsController.dispose();
    _longTermGoalsController.dispose();
    super.dispose();
  }

  // ==========================================
  // HELPERS
  // ==========================================

  String? _optionalText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  int? _optionalInt(String value) => int.tryParse(value.trim());

  double? _optionalDouble(String value) => double.tryParse(value.trim());

  List<String> _parseList(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  void _addCustomChip(Set<String> target, TextEditingController controller) {
    final items = _parseList(controller.text);
    if (items.isEmpty) return;
    setState(() {
      for (final item in items) {
        target.add(item);
        _skillLevels.putIfAbsent(item, () => 'Beginner');
      }
      controller.clear();
    });
  }

  // ==========================================
  // DATE PICKER
  // ==========================================

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 19),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Select your date of birth',
    );

    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = selectedDate;
        if (_ageController.text.trim().isEmpty) {
          var age = now.year - selectedDate.year;
          if (now.month < selectedDate.month ||
              (now.month == selectedDate.month && now.day < selectedDate.day)) {
            age--;
          }
          if (age > 0) _ageController.text = age.toString();
        }
      });
    }
  }

  // ==========================================
  // SAVE PROFILE
  // ==========================================

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before saving.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final activeSkills = {..._languages, ..._frameworks, ..._tools};
      final filteredLevels = <String, String>{};
      for (final skill in activeSkills) {
        filteredLevels[skill] = _skillLevels[skill] ?? 'Beginner';
      }

      final profile = StudentProfileModel(
        name: _nameController.text.trim(),
        age: _optionalInt(_ageController.text),
        dateOfBirth: _dateOfBirth,
        location: _optionalText(_locationController.text),
        college: _optionalText(_collegeController.text),
        degree: _optionalText(_degreeController.text),
        branch: _optionalText(_branchController.text),
        semester: _optionalText(_semesterController.text),
        graduationYear: _optionalInt(_graduationYearController.text),
        careerGoal: _optionalText(_careerGoalController.text),
        preferredJobRole: _optionalText(_jobRoleController.text),
        preferredDomain: _optionalText(_domainController.text),
        targetCompanies: _parseList(_companiesController.text),
        programmingLanguages: _languages.toList(),
        frameworks: _frameworks.toList(),
        tools: _tools.toList(),
        skillLevels: filteredLevels,
        dailyAvailableHours: _optionalDouble(_dailyHoursController.text),
        learningPreference: _learningPreference,
        shortTermGoals: _parseList(_shortTermGoalsController.text),
        longTermGoals: _parseList(_longTermGoalsController.text),
        preferredLanguage: _preferredLanguage,
        aiResponseStyle: _aiResponseStyle,
      );

      await context.read<AppProvider>().saveStudentProfile(profile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Student profile updated successfully.'
                : 'Profile saved! Welcome to SkillPathAI.',
          ),
        ),
      );

      if (widget.isEditing) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AppShell(onThemeToggle: widget.onThemeToggle),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to save profile: $error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ==========================================
  // UI BUILDERS
  // ==========================================

  Widget _responsivePair(Widget first, Widget second, bool isWide) {
    if (!isWide) {
      return Column(children: [first, second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 16),
        Expanded(child: second),
      ],
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        validator:
            validator ??
            (required
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your $label';
                    }
                    return null;
                  }
                : null),
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _chipSelector({
    required String label,
    required List<String> suggestions,
    required Set<String> selected,
    required TextEditingController customController,
    required String customHint,
  }) {
    final allOptions = <String>{...suggestions, ...selected}.toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allOptions.map((item) {
              final isSelected = selected.contains(item);
              return FilterChip(
                label: Text(item),
                selected: isSelected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selected.add(item);
                      _skillLevels.putIfAbsent(item, () => 'Beginner');
                    } else {
                      selected.remove(item);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: customController,
                  decoration: InputDecoration(
                    hintText: customHint,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) =>
                      _addCustomChip(selected, customController),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _addCustomChip(selected, customController),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skillLevelsEditor() {
    final selectedSkills = {..._languages, ..._frameworks, ..._tools}.toList();
    if (selectedSkills.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Skill Levels',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Help SkillPath AI tailor roadmap difficulty accurately.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ...selectedSkills.map((skill) {
              final level = _skillLevels[skill] ?? 'Beginner';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        skill,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      segments: const [
                        ButtonSegment(
                          value: 'Beginner',
                          label: Text('Beg', style: TextStyle(fontSize: 11)),
                        ),
                        ButtonSegment(
                          value: 'Intermediate',
                          label: Text('Int', style: TextStyle(fontSize: 11)),
                        ),
                        ButtonSegment(
                          value: 'Advanced',
                          label: Text('Adv', style: TextStyle(fontSize: 11)),
                        ),
                      ],
                      selected: {level},
                      onSelectionChanged: (values) {
                        setState(() {
                          _skillLevels[skill] = values.first;
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle, IconData icon) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Student Profile' : 'Student Onboarding',
        ),
        actions: [
          IconButton(
            onPressed: widget.onThemeToggle,
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            tooltip: 'Toggle theme',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 20,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditing
                              ? 'Update your profile details'
                              : 'Let’s personalize your learning journey.',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'SkillPath AI uses this profile locally to personalize '
                          'roadmaps, tasks, study schedules, and career advice.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '* Full Name is required. All other fields are optional '
                          'and editable later.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),

                        // PERSONAL INFORMATION
                        _sectionHeader(
                          'Personal Information',
                          'Basic details about you',
                          Icons.person_outline,
                        ),
                        _textField(
                          label: 'Full Name',
                          controller: _nameController,
                          hint: 'Enter your full name',
                          icon: Icons.person,
                          required: true,
                        ),
                        _responsivePair(
                          _textField(
                            label: 'Age',
                            controller: _ageController,
                            hint: 'e.g. 20',
                            icon: Icons.cake_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final n = int.tryParse(value.trim());
                              if (n == null || n < 10 || n > 100) {
                                return 'Enter a valid age (10–100)';
                              }
                              return null;
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: InkWell(
                              onTap: _selectDateOfBirth,
                              borderRadius: BorderRadius.circular(14),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Date of Birth',
                                  prefixIcon: const Icon(Icons.calendar_month),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  _dateOfBirth == null
                                      ? 'Select date of birth'
                                      : DateFormat('dd MMM yyyy')
                                            .format(_dateOfBirth!),
                                  style: TextStyle(
                                    color: _dateOfBirth == null
                                        ? theme.hintColor
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          isWide,
                        ),
                        _textField(
                          label: 'Location',
                          controller: _locationController,
                          hint: 'City, State, Country',
                          icon: Icons.location_on_outlined,
                        ),

                        // EDUCATION
                        _sectionHeader(
                          'Education',
                          'Your academic background',
                          Icons.school_outlined,
                        ),
                        _textField(
                          label: 'College / University',
                          controller: _collegeController,
                          hint: 'Your college or university name',
                          icon: Icons.account_balance,
                        ),
                        _responsivePair(
                          _textField(
                            label: 'Degree',
                            controller: _degreeController,
                            hint: 'e.g. B.Tech, BCA, MCA',
                            icon: Icons.workspace_premium_outlined,
                          ),
                          _textField(
                            label: 'Branch / Specialization',
                            controller: _branchController,
                            hint: 'e.g. Computer Science',
                            icon: Icons.category_outlined,
                          ),
                          isWide,
                        ),
                        _responsivePair(
                          _textField(
                            label: 'Current Semester',
                            controller: _semesterController,
                            hint: 'e.g. 4th Semester',
                            icon: Icons.menu_book_outlined,
                          ),
                          _textField(
                            label: 'Graduation Year',
                            controller: _graduationYearController,
                            hint: 'e.g. 2027',
                            icon: Icons.event_available_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final y = int.tryParse(value.trim());
                              if (y == null || y < 2000 || y > 2045) {
                                return 'Enter a valid year (2000–2045)';
                              }
                              return null;
                            },
                          ),
                          isWide,
                        ),

                        // CAREER
                        _sectionHeader(
                          'Career Goals',
                          'Where do you want to go?',
                          Icons.rocket_launch_outlined,
                        ),
                        _textField(
                          label: 'Career Goal',
                          controller: _careerGoalController,
                          hint: 'e.g. Become an Android & AI Engineer',
                          icon: Icons.flag_outlined,
                          maxLines: 2,
                        ),
                        _responsivePair(
                          _textField(
                            label: 'Preferred Job Role',
                            controller: _jobRoleController,
                            hint: 'e.g. Flutter Developer',
                            icon: Icons.work_outline,
                          ),
                          _textField(
                            label: 'Preferred Technology / Domain',
                            controller: _domainController,
                            hint: 'e.g. Mobile Development, AI/ML',
                            icon: Icons.hub_outlined,
                          ),
                          isWide,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _suggestedDomains.map((domain) {
                            return ActionChip(
                              label: Text(
                                domain,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () {
                                setState(() => _domainController.text = domain);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        _textField(
                          label: 'Target Companies (comma-separated)',
                          controller: _companiesController,
                          hint: 'Google, Microsoft, Amazon, Startups',
                          icon: Icons.business_outlined,
                        ),

                        // TECHNICAL SKILLS
                        _sectionHeader(
                          'Technical Skills',
                          'Select skills you already know and set levels',
                          Icons.code,
                        ),
                        _chipSelector(
                          label: 'Programming Languages',
                          suggestions: _suggestedLanguages,
                          selected: _languages,
                          customController: _customLangController,
                          customHint: 'Add another language (e.g. Rust, Ruby)',
                        ),
                        _chipSelector(
                          label: 'Frameworks & Libraries',
                          suggestions: _suggestedFrameworks,
                          selected: _frameworks,
                          customController: _customFrameworkController,
                          customHint: 'Add another framework (e.g. Next.js)',
                        ),
                        _chipSelector(
                          label: 'Tools & Technologies',
                          suggestions: _suggestedTools,
                          selected: _tools,
                          customController: _customToolController,
                          customHint: 'Add another tool (e.g. Firebase, AWS)',
                        ),
                        _skillLevelsEditor(),

                        // LEARNING PREFERENCES
                        _sectionHeader(
                          'Learning Preferences',
                          'How do you prefer to study?',
                          Icons.psychology_outlined,
                        ),
                        _responsivePair(
                          _textField(
                            label: 'Daily Available Study Hours',
                            controller: _dailyHoursController,
                            hint: 'e.g. 2.5',
                            icon: Icons.schedule,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final h = double.tryParse(value.trim());
                              if (h == null || h <= 0 || h > 18) {
                                return 'Enter hours between 0.5 and 18';
                              }
                              return null;
                            },
                          ),
                          _dropdownField(
                            label: 'Preferred Learning Style',
                            value: _learningPreference,
                            items: _learningStyles,
                            icon: Icons.auto_stories_outlined,
                            onChanged: (value) =>
                                setState(() => _learningPreference = value),
                          ),
                          isWide,
                        ),
                        _responsivePair(
                          _dropdownField(
                            label: 'Preferred Language',
                            value: _preferredLanguage,
                            items: _languagesList,
                            icon: Icons.translate,
                            onChanged: (value) =>
                                setState(() => _preferredLanguage = value),
                          ),
                          _dropdownField(
                            label: 'AI Response Style',
                            value: _aiResponseStyle,
                            items: _aiStyles,
                            icon: Icons.auto_awesome,
                            onChanged: (value) =>
                                setState(() => _aiResponseStyle = value),
                          ),
                          isWide,
                        ),

                        // GOALS
                        _sectionHeader(
                          'Personal Goals',
                          'Separate multiple goals with commas',
                          Icons.track_changes_outlined,
                        ),
                        _textField(
                          label: 'Short-Term Goals (next 3 months)',
                          controller: _shortTermGoalsController,
                          hint: 'Learn Kotlin, Build 2 projects, Solve 50 DSA',
                          icon: Icons.flag,
                          maxLines: 2,
                        ),
                        _textField(
                          label: 'Long-Term Goals (1–2 years)',
                          controller: _longTermGoalsController,
                          hint: 'Land a software internship, Contribute to OSS',
                          icon: Icons.emoji_events_outlined,
                          maxLines: 2,
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _saveProfile,
                            icon: _isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    widget.isEditing
                                        ? Icons.save_outlined
                                        : Icons.arrow_forward,
                                  ),
                            label: Text(
                              _isSaving
                                  ? 'Saving Profile...'
                                  : widget.isEditing
                                  ? 'Save Changes'
                                  : 'Save & Continue',
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            'Your information stays locally on your device.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
