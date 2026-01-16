class CareerPath {
  final String id;
  final String title;
  final String description;
  final String industry;
  final List<String> requiredSkills;
  final List<String> recommendedSkills;
  final int estimatedYears;
  final List<RoleTransition> transitions;
  final double matchScore; // 0-100
  final String? reason;

  CareerPath({
    required this.id,
    required this.title,
    required this.description,
    required this.industry,
    this.requiredSkills = const [],
    this.recommendedSkills = const [],
    this.estimatedYears = 0,
    this.transitions = const [],
    this.matchScore = 0.0,
    this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'industry': industry,
      'requiredSkills': requiredSkills,
      'recommendedSkills': recommendedSkills,
      'estimatedYears': estimatedYears,
      'transitions': transitions.map((t) => t.toJson()).toList(),
      'matchScore': matchScore,
      'reason': reason,
    };
  }

  factory CareerPath.fromJson(Map<String, dynamic> json) {
    return CareerPath(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      industry: json['industry'] as String,
      requiredSkills: List<String>.from(json['requiredSkills'] as List? ?? []),
      recommendedSkills:
          List<String>.from(json['recommendedSkills'] as List? ?? []),
      estimatedYears: json['estimatedYears'] as int? ?? 0,
      transitions: (json['transitions'] as List? ?? [])
          .map((t) => RoleTransition.fromJson(t as Map<String, dynamic>))
          .toList(),
      matchScore: (json['matchScore'] as num?)?.toDouble() ?? 0.0,
      reason: json['reason'] as String?,
    );
  }
}

class RoleTransition {
  final String role;
  final int yearsFromStart;
  final List<String> skillsNeeded;
  final String description;

  RoleTransition({
    required this.role,
    required this.yearsFromStart,
    this.skillsNeeded = const [],
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'yearsFromStart': yearsFromStart,
      'skillsNeeded': skillsNeeded,
      'description': description,
    };
  }

  factory RoleTransition.fromJson(Map<String, dynamic> json) {
    return RoleTransition(
      role: json['role'] as String,
      yearsFromStart: json['yearsFromStart'] as int? ?? 0,
      skillsNeeded: List<String>.from(json['skillsNeeded'] as List? ?? []),
      description: json['description'] as String,
    );
  }
}

class SkillGap {
  final String skill;
  final int currentLevel;
  final int requiredLevel;
  final int priority; // 1-5, 5 being highest
  final List<LearningResource> resources;
  final String? reason;

  SkillGap({
    required this.skill,
    required this.currentLevel,
    required this.requiredLevel,
    this.priority = 1,
    this.resources = const [],
    this.reason,
  });

  int get gap => requiredLevel - currentLevel;
  double get progress => (currentLevel / requiredLevel * 100).clamp(0, 100);
}

class LearningResource {
  final String id;
  final String title;
  final String type; // course, article, video, book, etc.
  final String url;
  final String? description;
  final int? estimatedHours;
  final double? rating;

  LearningResource({
    required this.id,
    required this.title,
    required this.type,
    required this.url,
    this.description,
    this.estimatedHours,
    this.rating,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'url': url,
      'description': description,
      'estimatedHours': estimatedHours,
      'rating': rating,
    };
  }

  factory LearningResource.fromJson(Map<String, dynamic> json) {
    return LearningResource(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      url: json['url'] as String,
      description: json['description'] as String?,
      estimatedHours: json['estimatedHours'] as int?,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }
}

