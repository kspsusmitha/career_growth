enum UserType { normal, admin }

class UserModel {
  final String id;
  final String email;
  final String? name;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isOnboarded;
  final UserProfile? profile;
  final UserType userType;

  UserModel({
    required this.id,
    required this.email,
    this.name,
    this.phoneNumber,
    required this.createdAt,
    this.lastLoginAt,
    this.isOnboarded = false,
    this.profile,
    this.userType = UserType.normal,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isOnboarded': isOnboarded,
      'profile': profile?.toJson(),
      'userType': userType.toString().split('.').last,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      isOnboarded: json['isOnboarded'] as bool? ?? false,
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      userType: json['userType'] != null
          ? (json['userType'] == 'admin' ? UserType.admin : UserType.normal)
          : UserType.normal,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isOnboarded,
    UserProfile? profile,
    UserType? userType,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      profile: profile ?? this.profile,
      userType: userType ?? this.userType,
    );
  }
}

class UserProfile {
  final String? educationalBackground;
  final List<String> skills;
  final List<String> interests;
  final String? experience;
  final List<String> careerAspirations;
  final String? currentRole;
  final String? targetRole;
  final Map<String, int> skillLevels; // skill name -> level (1-10)
  final List<CareerMilestone> milestones;
  final DateTime? lastUpdated;

  UserProfile({
    this.educationalBackground,
    this.skills = const [],
    this.interests = const [],
    this.experience,
    this.careerAspirations = const [],
    this.currentRole,
    this.targetRole,
    this.skillLevels = const {},
    this.milestones = const [],
    this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'educationalBackground': educationalBackground,
      'skills': skills,
      'interests': interests,
      'experience': experience,
      'careerAspirations': careerAspirations,
      'currentRole': currentRole,
      'targetRole': targetRole,
      'skillLevels': skillLevels,
      'milestones': milestones.map((m) => m.toJson()).toList(),
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      educationalBackground: json['educationalBackground'] as String?,
      skills: List<String>.from(json['skills'] as List? ?? []),
      interests: List<String>.from(json['interests'] as List? ?? []),
      experience: json['experience'] as String?,
      careerAspirations:
          List<String>.from(json['careerAspirations'] as List? ?? []),
      currentRole: json['currentRole'] as String?,
      targetRole: json['targetRole'] as String?,
      skillLevels: Map<String, int>.from(json['skillLevels'] as Map? ?? {}),
      milestones: (json['milestones'] as List? ?? [])
          .map((m) => CareerMilestone.fromJson(m as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }

  UserProfile copyWith({
    String? educationalBackground,
    List<String>? skills,
    List<String>? interests,
    String? experience,
    List<String>? careerAspirations,
    String? currentRole,
    String? targetRole,
    Map<String, int>? skillLevels,
    List<CareerMilestone>? milestones,
    DateTime? lastUpdated,
  }) {
    return UserProfile(
      educationalBackground: educationalBackground ?? this.educationalBackground,
      skills: skills ?? this.skills,
      interests: interests ?? this.interests,
      experience: experience ?? this.experience,
      careerAspirations: careerAspirations ?? this.careerAspirations,
      currentRole: currentRole ?? this.currentRole,
      targetRole: targetRole ?? this.targetRole,
      skillLevels: skillLevels ?? this.skillLevels,
      milestones: milestones ?? this.milestones,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class CareerMilestone {
  final String id;
  final String title;
  final String description;
  final DateTime achievedAt;
  final String? category;

  CareerMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.achievedAt,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'achievedAt': achievedAt.toIso8601String(),
      'category': category,
    };
  }

  factory CareerMilestone.fromJson(Map<String, dynamic> json) {
    return CareerMilestone(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      achievedAt: DateTime.parse(json['achievedAt'] as String),
      category: json['category'] as String?,
    );
  }
}

