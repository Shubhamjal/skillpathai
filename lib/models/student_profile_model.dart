class StudentProfileModel {
  // =========================
  // PERSONAL INFORMATION
  // =========================

  final String name;
  final int? age;
  final DateTime? dateOfBirth;
  final String? location;

  // =========================
  // EDUCATION INFORMATION
  // =========================

  final String? college;
  final String? degree;
  final String? branch;
  final String? semester;
  final int? graduationYear;

  // =========================
  // CAREER INFORMATION
  // =========================

  final String? careerGoal;
  final String? preferredJobRole;
  final List<String> targetCompanies;
  final String? preferredDomain;

  // =========================
  // TECHNICAL INFORMATION
  // =========================

  final List<String> programmingLanguages;
  final List<String> frameworks;
  final List<String> tools;
  final Map<String, String> skillLevels;

  // =========================
  // LEARNING INFORMATION
  // =========================

  final double? dailyAvailableHours;
  final String? learningPreference;

  // =========================
  // GOALS
  // =========================

  final List<String> shortTermGoals;
  final List<String> longTermGoals;

  // =========================
  // PREFERENCES
  // =========================

  final String? preferredLanguage;
  final String? aiResponseStyle;

  // =========================
  // CONSTRUCTOR
  // =========================

  const StudentProfileModel({
    required this.name,
    this.age,
    this.dateOfBirth,
    this.location,
    this.college,
    this.degree,
    this.branch,
    this.semester,
    this.graduationYear,
    this.careerGoal,
    this.preferredJobRole,
    this.targetCompanies = const [],
    this.preferredDomain,
    this.programmingLanguages = const [],
    this.frameworks = const [],
    this.tools = const [],
    this.skillLevels = const {},
    this.dailyAvailableHours,
    this.learningPreference,
    this.shortTermGoals = const [],
    this.longTermGoals = const [],
    this.preferredLanguage,
    this.aiResponseStyle,
  });

  // =========================
  // SERIALIZATION
  // =========================

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'location': location,
      'college': college,
      'degree': degree,
      'branch': branch,
      'semester': semester,
      'graduationYear': graduationYear,
      'careerGoal': careerGoal,
      'preferredJobRole': preferredJobRole,
      'targetCompanies': targetCompanies,
      'preferredDomain': preferredDomain,
      'programmingLanguages': programmingLanguages,
      'frameworks': frameworks,
      'tools': tools,
      'skillLevels': skillLevels,
      'dailyAvailableHours': dailyAvailableHours,
      'learningPreference': learningPreference,
      'shortTermGoals': shortTermGoals,
      'longTermGoals': longTermGoals,
      'preferredLanguage': preferredLanguage,
      'aiResponseStyle': aiResponseStyle,
    };
  }

  // =========================
  // DESERIALIZATION
  // =========================

  static List<String> _safeStringList(dynamic value) {
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static Map<String, String> _safeStringMap(dynamic value) {
    if (value is Map) {
      final result = <String, String>{};
      value.forEach((k, v) {
        final key = k?.toString().trim() ?? '';
        final val = v?.toString().trim() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          result[key] = val;
        }
      });
      return result;
    }
    return const {};
  }

  static String? _safeNullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      name: json['name']?.toString().trim() ?? '',
      age: (json['age'] as num?)?.toInt(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      location: _safeNullableString(json['location']),
      college: _safeNullableString(json['college']),
      degree: _safeNullableString(json['degree']),
      branch: _safeNullableString(json['branch']),
      semester: _safeNullableString(json['semester']),
      graduationYear: (json['graduationYear'] as num?)?.toInt(),
      careerGoal: _safeNullableString(json['careerGoal']),
      preferredJobRole: _safeNullableString(json['preferredJobRole']),
      targetCompanies: _safeStringList(json['targetCompanies']),
      preferredDomain: _safeNullableString(json['preferredDomain']),
      programmingLanguages: _safeStringList(json['programmingLanguages']),
      frameworks: _safeStringList(json['frameworks']),
      tools: _safeStringList(json['tools']),
      skillLevels: _safeStringMap(json['skillLevels']),
      dailyAvailableHours: (json['dailyAvailableHours'] as num?)?.toDouble(),
      learningPreference: _safeNullableString(json['learningPreference']),
      shortTermGoals: _safeStringList(json['shortTermGoals']),
      longTermGoals: _safeStringList(json['longTermGoals']),
      preferredLanguage: _safeNullableString(json['preferredLanguage']),
      aiResponseStyle: _safeNullableString(json['aiResponseStyle']),
    );
  }

  // =========================
  // COPY WITH
  // =========================

  static const Object _unset = Object();

  StudentProfileModel copyWith({
    String? name,
    Object? age = _unset,
    Object? dateOfBirth = _unset,
    Object? location = _unset,
    Object? college = _unset,
    Object? degree = _unset,
    Object? branch = _unset,
    Object? semester = _unset,
    Object? graduationYear = _unset,
    Object? careerGoal = _unset,
    Object? preferredJobRole = _unset,
    List<String>? targetCompanies,
    Object? preferredDomain = _unset,
    List<String>? programmingLanguages,
    List<String>? frameworks,
    List<String>? tools,
    Map<String, String>? skillLevels,
    Object? dailyAvailableHours = _unset,
    Object? learningPreference = _unset,
    List<String>? shortTermGoals,
    List<String>? longTermGoals,
    Object? preferredLanguage = _unset,
    Object? aiResponseStyle = _unset,
  }) {
    return StudentProfileModel(
      name: name ?? this.name,
      age: age == _unset ? this.age : age as int?,
      dateOfBirth: dateOfBirth == _unset
          ? this.dateOfBirth
          : dateOfBirth as DateTime?,
      location: location == _unset ? this.location : location as String?,
      college: college == _unset ? this.college : college as String?,
      degree: degree == _unset ? this.degree : degree as String?,
      branch: branch == _unset ? this.branch : branch as String?,
      semester: semester == _unset ? this.semester : semester as String?,
      graduationYear: graduationYear == _unset
          ? this.graduationYear
          : graduationYear as int?,
      careerGoal: careerGoal == _unset
          ? this.careerGoal
          : careerGoal as String?,
      preferredJobRole: preferredJobRole == _unset
          ? this.preferredJobRole
          : preferredJobRole as String?,
      targetCompanies: targetCompanies ?? this.targetCompanies,
      preferredDomain: preferredDomain == _unset
          ? this.preferredDomain
          : preferredDomain as String?,
      programmingLanguages: programmingLanguages ?? this.programmingLanguages,
      frameworks: frameworks ?? this.frameworks,
      tools: tools ?? this.tools,
      skillLevels: skillLevels ?? this.skillLevels,
      dailyAvailableHours: dailyAvailableHours == _unset
          ? this.dailyAvailableHours
          : dailyAvailableHours as double?,
      learningPreference: learningPreference == _unset
          ? this.learningPreference
          : learningPreference as String?,
      shortTermGoals: shortTermGoals ?? this.shortTermGoals,
      longTermGoals: longTermGoals ?? this.longTermGoals,
      preferredLanguage: preferredLanguage == _unset
          ? this.preferredLanguage
          : preferredLanguage as String?,
      aiResponseStyle: aiResponseStyle == _unset
          ? this.aiResponseStyle
          : aiResponseStyle as String?,
    );
  }
}
