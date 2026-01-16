import '../models/career_path_model.dart';
import '../models/user_model.dart';
import 'gemini_service.dart';
import 'local_storage_service.dart';
import 'dart:convert';

class CareerService {
  final GeminiService _geminiService = GeminiService();
  final LocalStorageService _storage = LocalStorageService();

  Future<List<CareerPath>> getCareerRecommendations(UserProfile profile) async {
    try {
      // Check cache first
      final cached = await _getCachedRecommendations();
      if (cached.isNotEmpty) {
        return cached;
      }

      // Generate recommendations using AI
      final profileData = {
        'educationalBackground': profile.educationalBackground,
        'skills': profile.skills,
        'interests': profile.interests,
        'experience': profile.experience,
        'careerAspirations': profile.careerAspirations,
        'currentRole': profile.currentRole,
        'targetRole': profile.targetRole,
        'skillLevels': profile.skillLevels,
      };

      final recommendations = await _geminiService.analyzeProfile(profileData);
      final careerPaths = recommendations.map((r) {
        return CareerPath(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: r['title'] as String? ?? 'Unknown',
          description: r['description'] as String? ?? '',
          industry: r['industry'] as String? ?? '',
          requiredSkills: List<String>.from(r['requiredSkills'] as List? ?? []),
          recommendedSkills:
              List<String>.from(r['recommendedSkills'] as List? ?? []),
          estimatedYears: r['estimatedYears'] as int? ?? 0,
          matchScore: (r['matchScore'] as num?)?.toDouble() ?? 0.0,
          reason: r['reason'] as String?,
        );
      }).toList();

      // Cache recommendations
      await _cacheRecommendations(careerPaths);

      return careerPaths;
    } catch (e) {
      throw Exception('Failed to get career recommendations: $e');
    }
  }

  Future<List<SkillGap>> analyzeSkillGaps(
      UserProfile profile, String targetRole) async {
    try {
      final currentSkills = {
        'skills': profile.skills,
        'skillLevels': profile.skillLevels,
      };

      final targetRoleData = {
        'role': targetRole,
        'requiredSkills': [], // Would be populated from role database
      };

      final gaps = await _geminiService.analyzeSkillGaps(
          currentSkills, targetRoleData);
      return gaps.map((g) {
        return SkillGap(
          skill: g['skill'] as String? ?? '',
          currentLevel: g['currentLevel'] as int? ?? 0,
          requiredLevel: g['requiredLevel'] as int? ?? 10,
          priority: g['priority'] as int? ?? 1,
          reason: g['reason'] as String?,
          resources: (g['resources'] as List? ?? [])
              .map((r) => LearningResource.fromJson(r as Map<String, dynamic>))
              .toList(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to analyze skill gaps: $e');
    }
  }

  Future<void> _cacheRecommendations(List<CareerPath> paths) async {
    final pathsJson = jsonEncode(paths.map((p) => p.toJson()).toList());
    await _storage.setString('cached_recommendations', pathsJson);
  }

  Future<List<CareerPath>> _getCachedRecommendations() async {
    final pathsJson = await _storage.getString('cached_recommendations');
    if (pathsJson == null) return [];
    final List<dynamic> pathsList = jsonDecode(pathsJson);
    return pathsList
        .map((p) => CareerPath.fromJson(p as Map<String, dynamic>))
        .toList();
  }
}

