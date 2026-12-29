class SkillModel {
  final String id;
  final String name;
  final String category;
  final String level;
  final double progress;
  final String iconName;

  const SkillModel({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    required this.progress,
    required this.iconName,
  });

  SkillModel copyWith({
    String? name,
    String? category,
    String? level,
    double? progress,
    String? iconName,
  }) {
    return SkillModel(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      level: level ?? this.level,
      progress: progress ?? this.progress,
      iconName: iconName ?? this.iconName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'level': level,
      'progress': progress,
      'iconName': iconName,
    };
  }

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    return SkillModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      level: json['level'] as String,
      progress: (json['progress'] as num).toDouble(),
      iconName: json['iconName'] as String,
    );
  }
}
