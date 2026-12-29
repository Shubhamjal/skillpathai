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

  // =========================
  // TECHNICAL INFORMATION
  // =========================

  final List<String> programmingLanguages;
  final List<String> frameworks;
  final List<String> tools;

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
    this.programmingLanguages = const [],
    this.frameworks = const [],
    this.tools = const [],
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
      'programmingLanguages': programmingLanguages,
      'frameworks': frameworks,
      'tools': tools,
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

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      name: json['name'] ?? '',
      age: (json['age'] as num?)?.toInt(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      location: json['location'],
      college: json['college'],
      degree: json['degree'],
      branch: json['branch'],
      semester: json['semester'],
      graduationYear: (json['graduationYear'] as num?)?.toInt(),
      careerGoal: json['careerGoal'],
      preferredJobRole: json['preferredJobRole'],
      targetCompanies: List<String>.from(
        json['targetCompanies'] ?? [],
      ),
      programmingLanguages: List<String>.from(
        json['programmingLanguages'] ?? [],
      ),
      frameworks: List<String>.from(
        json['frameworks'] ?? [],
      ),
      tools: List<String>.from(
        json['tools'] ?? [],
      ),
      dailyAvailableHours:
      (json['dailyAvailableHours'] as num?)?.toDouble(),
      learningPreference: json['learningPreference'],
      shortTermGoals: List<String>.from(
        json['shortTermGoals'] ?? [],
      ),
      longTermGoals: List<String>.from(
        json['longTermGoals'] ?? [],
      ),
      preferredLanguage: json['preferredLanguage'],
      aiResponseStyle: json['aiResponseStyle'],
    );
  }

  // =========================
  // COPY WITH
  // =========================

  StudentProfileModel copyWith({
    String? name,
    int? age,
    DateTime? dateOfBirth,
    String? location,
    String? college,
    String? degree,
    String? branch,
    String? semester,
    int? graduationYear,
    String? careerGoal,
    String? preferredJobRole,
    List<String>? targetCompanies,
    List<String>? programmingLanguages,
    List<String>? frameworks,
    List<String>? tools,
    double? dailyAvailableHours,
    String? learningPreference,
    List<String>? shortTermGoals,
    List<String>? longTermGoals,
    String? preferredLanguage,
    String? aiResponseStyle,
  }) {
    return StudentProfileModel(
      name: name ?? this.name,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      location: location ?? this.location,
      college: college ?? this.college,
      degree: degree ?? this.degree,
      branch: branch ?? this.branch,
      semester: semester ?? this.semester,
      graduationYear: graduationYear ?? this.graduationYear,
      careerGoal: careerGoal ?? this.careerGoal,
      preferredJobRole: preferredJobRole ?? this.preferredJobRole,
      targetCompanies: targetCompanies ?? this.targetCompanies,
      programmingLanguages:
      programmingLanguages ?? this.programmingLanguages,
      frameworks: frameworks ?? this.frameworks,
      tools: tools ?? this.tools,
      dailyAvailableHours:
      dailyAvailableHours ?? this.dailyAvailableHours,
      learningPreference:
      learningPreference ?? this.learningPreference,
      shortTermGoals: shortTermGoals ?? this.shortTermGoals,
      longTermGoals: longTermGoals ?? this.longTermGoals,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      aiResponseStyle: aiResponseStyle ?? this.aiResponseStyle,
    );
  }
}