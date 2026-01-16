class SimilarUser {
  final String id;
  final String name;
  final String? currentRole;
  final String? targetRole;
  final List<String> skills;
  final double similarityScore; // 0-100
  final String? bio;
  final bool isMentor;
  final bool isConnected;

  SimilarUser({
    required this.id,
    required this.name,
    this.currentRole,
    this.targetRole,
    this.skills = const [],
    this.similarityScore = 0.0,
    this.bio,
    this.isMentor = false,
    this.isConnected = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'currentRole': currentRole,
      'targetRole': targetRole,
      'skills': skills,
      'similarityScore': similarityScore,
      'bio': bio,
      'isMentor': isMentor,
      'isConnected': isConnected,
    };
  }

  factory SimilarUser.fromJson(Map<String, dynamic> json) {
    return SimilarUser(
      id: json['id'] as String,
      name: json['name'] as String,
      currentRole: json['currentRole'] as String?,
      targetRole: json['targetRole'] as String?,
      skills: List<String>.from(json['skills'] as List? ?? []),
      similarityScore: (json['similarityScore'] as num?)?.toDouble() ?? 0.0,
      bio: json['bio'] as String?,
      isMentor: json['isMentor'] as bool? ?? false,
      isConnected: json['isConnected'] as bool? ?? false,
    );
  }
}

