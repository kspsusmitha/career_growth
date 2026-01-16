import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';

class GeminiService {
  static const String _apiKey = 'AIzaSyChcxUCymMoKzf9ckJNJMRgw_oAlTPnYCs';
  static const String _modelName = 'gemini-flash-lite-latest';

  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: _modelName,
      apiKey: _apiKey,
    );
  }

  Future<String> generateText(String prompt) async {
    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? 'No response generated';
    } catch (e) {
      throw Exception('Failed to generate text: $e');
    }
  }

  Future<String> chat(List<Content> history, String userMessage) async {
    try {
      final chat = _model.startChat(history: history);
      final response = await chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'No response generated';
    } catch (e) {
      throw Exception('Failed to chat: $e');
    }
  }

  Future<List<Map<String, dynamic>>> analyzeProfile(
      Map<String, dynamic> profileData) async {
    try {
      final prompt = '''
Analyze the following user profile and provide career recommendations in JSON format.
Return a JSON array with career paths, each containing:
- title: string
- description: string
- industry: string
- requiredSkills: array of strings
- recommendedSkills: array of strings
- estimatedYears: number
- matchScore: number (0-100)
- reason: string explaining why this path matches

User Profile:
${jsonEncode(profileData)}

Return only valid JSON, no markdown formatting.
''';

      final response = await generateText(prompt);
      final cleanedResponse = _cleanJsonResponse(response);
      final jsonData = jsonDecode(cleanedResponse) as List;
      return jsonData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to analyze profile: $e');
    }
  }

  Future<List<Map<String, dynamic>>> analyzeSkillGaps(
      Map<String, dynamic> currentSkills,
      Map<String, dynamic> targetRole) async {
    try {
      final prompt = '''
Analyze skill gaps between current skills and target role requirements.
Return a JSON array with skill gaps, each containing:
- skill: string
- currentLevel: number (1-10)
- requiredLevel: number (1-10)
- priority: number (1-5, 5 being highest)
- reason: string
- resources: array of objects with title, type, url, description, estimatedHours

Current Skills:
${jsonEncode(currentSkills)}

Target Role:
${jsonEncode(targetRole)}

Return only valid JSON, no markdown formatting.
''';

      final response = await generateText(prompt);
      final cleanedResponse = _cleanJsonResponse(response);
      final jsonData = jsonDecode(cleanedResponse) as List;
      return jsonData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to analyze skill gaps: $e');
    }
  }

  Future<String> generateCareerGuidance(String question, String context) async {
    try {
      final prompt = '''
You are a career guidance AI assistant. Answer the following question based on the user's context.

User Context:
$context

Question: $question

Provide a helpful, personalized response.
''';

      return await generateText(prompt);
    } catch (e) {
      throw Exception('Failed to generate guidance: $e');
    }
  }

  Future<List<Map<String, dynamic>>> generateOnboardingQuestions(
      Map<String, dynamic>? existingAnswers) async {
    try {
      final prompt = '''
Generate the next 3-5 onboarding questions for a career growth app based on existing answers.
Return a JSON array with questions, each containing:
- question: string
- type: string (text, multiple_choice, multi_select)
- options: array of strings (if type is multiple_choice or multi_select)
- field: string (educationalBackground, skills, interests, experience, careerAspirations, currentRole, targetRole)

Existing Answers:
${existingAnswers != null ? jsonEncode(existingAnswers) : 'None'}

Return only valid JSON, no markdown formatting.
''';

      final response = await generateText(prompt);
      final cleanedResponse = _cleanJsonResponse(response);
      final jsonData = jsonDecode(cleanedResponse) as List;
      return jsonData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to generate questions: $e');
    }
  }

  String _cleanJsonResponse(String response) {
    // Remove markdown code blocks if present
    String cleaned = response.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }
}

