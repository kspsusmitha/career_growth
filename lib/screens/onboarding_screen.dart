import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_profile_provider.dart';
import '../services/gemini_service.dart';
import '../models/user_model.dart';
import '../utils/app_routes.dart';
import 'dart:convert';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final GeminiService _geminiService = GeminiService();
  int _currentStep = 0;
  Map<String, dynamic> _answers = {};
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  final Map<String, dynamic> _currentAnswer = {};

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    try {
      _questions = await _geminiService.generateOnboardingQuestions(null);
    } catch (e) {
      // Fallback questions if AI fails
      _questions = _getDefaultQuestions();
    }
    setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> _getDefaultQuestions() {
    return [
      {
        'question': 'What is your educational background?',
        'type': 'text',
        'field': 'educationalBackground',
      },
      {
        'question': 'What are your current skills? (comma-separated)',
        'type': 'text',
        'field': 'skills',
      },
      {
        'question': 'What are your career interests?',
        'type': 'text',
        'field': 'interests',
      },
      {
        'question': 'Describe your work experience',
        'type': 'text',
        'field': 'experience',
      },
      {
        'question': 'What is your current role?',
        'type': 'text',
        'field': 'currentRole',
      },
      {
        'question': 'What is your target role or career goal?',
        'type': 'text',
        'field': 'targetRole',
      },
    ];
  }

  Future<void> _handleAnswer(String answer) async {
    if (_currentStep < _questions.length) {
      final question = _questions[_currentStep];
      final field = question['field'] as String? ?? '';

      if (field == 'skills') {
        _answers[field] = answer.split(',').map((s) => s.trim()).toList();
      } else if (field == 'interests') {
        _answers[field] = answer.split(',').map((s) => s.trim()).toList();
      } else if (field == 'careerAspirations') {
        _answers[field] = answer.split(',').map((s) => s.trim()).toList();
      } else {
        _answers[field] = answer;
      }

      _currentAnswer.clear();
      _currentAnswer[field] = answer;

      if (_currentStep < _questions.length - 1) {
        setState(() => _currentStep++);
        // Generate next questions based on answers
        _loadNextQuestions();
      } else {
        await _completeOnboarding();
      }
    }
  }

  Future<void> _loadNextQuestions() async {
    try {
      final nextQuestions =
          await _geminiService.generateOnboardingQuestions(_answers);
      if (nextQuestions.isNotEmpty) {
        setState(() {
          _questions = nextQuestions;
        });
      }
    } catch (e) {
      // Continue with existing questions
    }
  }

  Future<void> _completeOnboarding() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profileProvider =
        Provider.of<UserProfileProvider>(context, listen: false);

    final profile = UserProfile(
      educationalBackground: _answers['educationalBackground'] as String?,
      skills: List<String>.from(_answers['skills'] as List? ?? []),
      interests: List<String>.from(_answers['interests'] as List? ?? []),
      experience: _answers['experience'] as String?,
      careerAspirations:
          List<String>.from(_answers['careerAspirations'] as List? ?? []),
      currentRole: _answers['currentRole'] as String?,
      targetRole: _answers['targetRole'] as String?,
      lastUpdated: DateTime.now(),
    );

    await profileProvider.updateProfile(profile);

    final user = authProvider.currentUser;
    if (user != null) {
      await authProvider.updateUser(user.copyWith(isOnboarded: true));
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  Widget _buildQuestionInput(Map<String, dynamic> question) {
    final type = question['type'] as String? ?? 'text';
    final questionText = question['question'] as String? ?? '';
    final options = question['options'] as List<dynamic>?;

    if (type == 'multiple_choice' && options != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            questionText,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          ...options.map((option) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ElevatedButton(
                onPressed: () => _handleAnswer(option.toString()),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.centerLeft,
                ),
                child: Text(option.toString()),
              ),
            );
          }).toList(),
        ],
      );
    } else {
      final field = question['field'] as String? ?? '';
      final controller = TextEditingController(
        text: _currentAnswer[field] as String? ?? '',
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            questionText,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Enter your answer',
              border: OutlineInputBorder(),
            ),
            maxLines: field == 'experience' ? 5 : 1,
            onChanged: (value) {
              _currentAnswer[field] = value;
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _handleAnswer(controller.text);
              }
            },
            child: const Text('Next'),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Onboarding'),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentStep < _questions.length
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LinearProgressIndicator(
                        value: (_currentStep + 1) / _questions.length,
                      ),
                      const SizedBox(height: 32),
                      Expanded(
                        child: _buildQuestionInput(_questions[_currentStep]),
                      ),
                    ],
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
    );
  }
}

