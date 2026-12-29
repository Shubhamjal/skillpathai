import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/student_profile_model.dart';
import '../../providers/app_provider.dart';
import '../../navigation/app_shell.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const OnboardingScreen({
    super.key,
    required this.onThemeToggle,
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
  final _companiesController = TextEditingController();

  // TECHNICAL INFORMATION
  final _languagesController = TextEditingController();
  final _frameworksController = TextEditingController();
  final _toolsController = TextEditingController();

  // LEARNING INFORMATION
  final _dailyHoursController = TextEditingController();

  String? _learningPreference;

  // GOALS
  final _shortTermGoalsController = TextEditingController();
  final _longTermGoalsController = TextEditingController();

  // PREFERENCES
  String? _preferredLanguage;
  String? _aiResponseStyle;

  bool _isSaving = false;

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
    _companiesController.dispose();

    _languagesController.dispose();
    _frameworksController.dispose();
    _toolsController.dispose();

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

  int? _optionalInt(String value) {
    return int.tryParse(value.trim());
  }

  double? _optionalDouble(String value) {
    return double.tryParse(value.trim());
  }

  List<String> _parseList(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  // ==========================================
  // DATE PICKER
  // ==========================================

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 18),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Select your date of birth',
    );

    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = selectedDate;
      });
    }
  }

  // ==========================================
  // SAVE PROFILE
  // ==========================================

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final profile = StudentProfileModel(
        name: _nameController.text.trim(),

        age: _optionalInt(_ageController.text),
        dateOfBirth: _dateOfBirth,
        location: _optionalText(_locationController.text),

        college: _optionalText(_collegeController.text),
        degree: _optionalText(_degreeController.text),
        branch: _optionalText(_branchController.text),
        semester: _optionalText(_semesterController.text),
        graduationYear:
        _optionalInt(_graduationYearController.text),

        careerGoal: _optionalText(_careerGoalController.text),
        preferredJobRole: _optionalText(_jobRoleController.text),
        targetCompanies: _parseList(_companiesController.text),

        programmingLanguages:
        _parseList(_languagesController.text),
        frameworks: _parseList(_frameworksController.text),
        tools: _parseList(_toolsController.text),

        dailyAvailableHours:
        _optionalDouble(_dailyHoursController.text),
        learningPreference: _learningPreference,

        shortTermGoals:
        _parseList(_shortTermGoalsController.text),
        longTermGoals:
        _parseList(_longTermGoalsController.text),

        preferredLanguage: _preferredLanguage,
        aiResponseStyle: _aiResponseStyle,
      );

      await context.read<AppProvider>().saveStudentProfile(profile);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AppShell(
            onThemeToggle: widget.onThemeToggle,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save profile: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // FORM FIELD
  // ==========================================

  Widget _textField({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = false,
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        validator: required
            ? (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your $label';
          }
          return null;
        }
            : null,
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ==========================================
  // SECTION HEADER
  // ==========================================

  Widget _sectionHeader(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 28,
        bottom: 18,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUILD SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: widget.onThemeToggle,
            icon: const Icon(Icons.dark_mode_outlined),
            tooltip: 'Toggle theme',
          ),
        ],
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // INTRODUCTION

                Text(
                  'Let’s personalize your learning journey.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Tell us a little about yourself. SkillPath AI '
                      'will use this information to understand your '
                      'background and create a personalized learning path.',
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 12),

                Text(
                  '* Name is required. All other fields are optional.',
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
                  hint: 'Enter your name',
                  icon: Icons.person,
                  required: true,
                ),

                _textField(
                  label: 'Age',
                  controller: _ageController,
                  hint: 'Your age',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                ),

                InkWell(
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
                          : '${_dateOfBirth!.day}/'
                          '${_dateOfBirth!.month}/'
                          '${_dateOfBirth!.year}',
                      style: TextStyle(
                        color: _dateOfBirth == null
                            ? theme.hintColor
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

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
                  hint: 'Your college name',
                  icon: Icons.account_balance,
                ),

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

                _textField(
                  label: 'Current Semester',
                  controller: _semesterController,
                  hint: 'e.g. 4th Semester',
                  icon: Icons.menu_book_outlined,
                ),

                _textField(
                  label: 'Expected Graduation Year',
                  controller: _graduationYearController,
                  hint: 'e.g. 2028',
                  icon: Icons.event_available_outlined,
                  keyboardType: TextInputType.number,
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
                  hint: 'e.g. Become a software engineer',
                  icon: Icons.flag_outlined,
                  maxLines: 2,
                ),

                _textField(
                  label: 'Preferred Job Role',
                  controller: _jobRoleController,
                  hint: 'e.g. Android Developer, AI Engineer',
                  icon: Icons.work_outline,
                ),

                _textField(
                  label: 'Target Companies',
                  controller: _companiesController,
                  hint: 'Google, Microsoft, Amazon',
                  icon: Icons.business_outlined,
                  maxLines: 2,
                ),

                // TECHNICAL SKILLS

                _sectionHeader(
                  'Technical Skills',
                  'What technologies do you know?',
                  Icons.code,
                ),

                _textField(
                  label: 'Programming Languages',
                  controller: _languagesController,
                  hint: 'Python, C++, Dart, Kotlin',
                  icon: Icons.terminal,
                  maxLines: 2,
                ),

                _textField(
                  label: 'Frameworks',
                  controller: _frameworksController,
                  hint: 'Flutter, React, Django',
                  icon: Icons.widgets_outlined,
                  maxLines: 2,
                ),

                _textField(
                  label: 'Tools & Technologies',
                  controller: _toolsController,
                  hint: 'Git, Docker, VS Code, Android Studio',
                  icon: Icons.build_outlined,
                  maxLines: 2,
                ),

                // LEARNING

                _sectionHeader(
                  'Learning Preferences',
                  'How do you prefer to learn?',
                  Icons.psychology_outlined,
                ),

                _textField(
                  label: 'Daily Available Hours',
                  controller: _dailyHoursController,
                  hint: 'e.g. 2.5',
                  icon: Icons.schedule,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),

                _dropdownField(
                  label: 'Learning Preference',
                  value: _learningPreference,
                  items: const [
                    'Video Tutorials',
                    'Reading Documentation',
                    'Practical Projects',
                    'Interactive Exercises',
                    'Mixed Learning',
                  ],
                  onChanged: (value) {
                    setState(() {
                      _learningPreference = value;
                    });
                  },
                ),

                // GOALS

                _sectionHeader(
                  'Personal Goals',
                  'What do you want to achieve?',
                  Icons.track_changes_outlined,
                ),

                _textField(
                  label: 'Short-Term Goals',
                  controller: _shortTermGoalsController,
                  hint: 'e.g. Learn Kotlin, Build 2 projects',
                  icon: Icons.flag,
                  maxLines: 3,
                ),

                _textField(
                  label: 'Long-Term Goals',
                  controller: _longTermGoalsController,
                  hint: 'e.g. Get a software development job',
                  icon: Icons.emoji_events_outlined,
                  maxLines: 3,
                ),

                // AI PREFERENCES

                _sectionHeader(
                  'AI Preferences',
                  'Customize your AI learning assistant',
                  Icons.auto_awesome,
                ),

                _dropdownField(
                  label: 'Preferred Language',
                  value: _preferredLanguage,
                  items: const [
                    'English',
                    'Hindi',
                    'Punjabi',
                  ],
                  onChanged: (value) {
                    setState(() {
                      _preferredLanguage = value;
                    });
                  },
                ),

                _dropdownField(
                  label: 'AI Response Style',
                  value: _aiResponseStyle,
                  items: const [
                    'Simple and Beginner Friendly',
                    'Detailed and Technical',
                    'Short and Direct',
                    'Step-by-Step Explanations',
                  ],
                  onChanged: (value) {
                    setState(() {
                      _aiResponseStyle = value;
                    });
                  },
                ),

                const SizedBox(height: 30),

                // SAVE BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 56,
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
                        : const Icon(Icons.arrow_forward),
                    label: Text(
                      _isSaving
                          ? 'Saving Profile...'
                          : 'Save & Continue',
                    ),
                  ),
                ),

                const SizedBox(height: 16),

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
  }
}