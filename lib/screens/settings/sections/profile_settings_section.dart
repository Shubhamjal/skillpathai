import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/student_profile_model.dart';
import '../../../providers/app_provider.dart';

class ProfileSettingsSection extends StatefulWidget {
  const ProfileSettingsSection({super.key});

  @override
  State<ProfileSettingsSection> createState() =>
      _ProfileSettingsSectionState();
}

class _ProfileSettingsSectionState
    extends State<ProfileSettingsSection> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _collegeController = TextEditingController();
  final _degreeController = TextEditingController();
  final _branchController = TextEditingController();
  final _semesterController = TextEditingController();
  final _careerController = TextEditingController();
  final _roleController = TextEditingController();
  final _languagesController = TextEditingController();
  final _hoursController = TextEditingController();

  bool _initialized = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    final profile = context.read<AppProvider>().studentProfile;

    if (profile != null) {
      _nameController.text = profile.name;
      _collegeController.text = profile.college ?? '';
      _degreeController.text = profile.degree ?? '';
      _branchController.text = profile.branch ?? '';
      _semesterController.text = profile.semester ?? '';
      _careerController.text = profile.careerGoal ?? '';
      _roleController.text = profile.preferredJobRole ?? '';
      _languagesController.text =
          profile.programmingLanguages.join(', ');
      _hoursController.text =
          profile.dailyAvailableHours?.toString() ?? '';
    }

    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _branchController.dispose();
    _semesterController.dispose();
    _careerController.dispose();
    _roleController.dispose();
    _languagesController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final oldProfile = provider.studentProfile;

    if (oldProfile == null) return;

    setState(() => _saving = true);

    final languages = _languagesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final updatedProfile = oldProfile.copyWith(
      name: _nameController.text.trim(),
      college: _collegeController.text.trim(),
      degree: _degreeController.text.trim(),
      branch: _branchController.text.trim(),
      semester: _semesterController.text.trim(),
      careerGoal: _careerController.text.trim(),
      preferredJobRole: _roleController.text.trim(),
      programmingLanguages: languages,
      dailyAvailableHours:
      double.tryParse(_hoursController.text.trim()),
    );

    try {
      await provider.saveStudentProfile(updatedProfile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student profile updated successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save profile: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _field(
      String label,
      TextEditingController controller, {
        String? hint,
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppProvider>().studentProfile;

    if (profile == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No student profile found. Complete onboarding first.',
          ),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Student Profile',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Update your academic and career information.'),
          const SizedBox(height: 24),

          _field(
            'Full Name',
            _nameController,
            validator: (value) =>
            value == null || value.trim().isEmpty
                ? 'Name is required'
                : null,
          ),

          _field('College / University', _collegeController),
          _field('Degree', _degreeController),
          _field('Branch', _branchController),
          _field('Semester', _semesterController),
          _field('Career Goal', _careerController),
          _field('Preferred Job Role', _roleController),

          _field(
            'Programming Languages',
            _languagesController,
            hint: 'Python, C++, Dart, Kotlin',
          ),

          _field(
            'Daily Available Study Hours',
            _hoursController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _saveProfile,
              icon: _saving
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving ? 'Saving...' : 'Save Profile',
              ),
            ),
          ),
        ],
      ),
    );
  }
}