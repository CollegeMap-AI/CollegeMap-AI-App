import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OpenAIService {
  static const String _defaultModel = 'gpt-4o';
  static const String _apiKey = String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

  final Dio _dio;

  OpenAIService({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://api.openai.com/v1'));


  Future<String> generateStudyPlan({
    required String className,
    required List<String> units,
    String model = _defaultModel,
  }) async {
    final prompt = _buildStudyPlanPrompt(className: className, units: units);

    try {
      final response = await _dio.post(
        '/chat/completions',
        options: Options(headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        }),
        data: jsonEncode({
          'model': model,
          'temperature': 0.7,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert study coach who creates practical, unit-based study plans.'
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;
      final content = choices != null && choices.isNotEmpty
          ? choices.first['message']['content'] as String? ?? ''
          : '';
      return content.isNotEmpty
          ? content
          : 'Unable to generate a study plan right now.';
    } on DioException catch (e) {
      final msg = e.response?.data is Map<String, dynamic>
          ? (e.response!.data['error']?['message'] ?? e.message)
          : e.message;
      return 'OpenAI error: $msg';
    } catch (e) {
      return 'Error generating study plan: $e';
    }
  }

  Future<String> generateStudyTactics({
    required String className,
    required String testTopic,
    required int currentScore,
    required int targetScore,
    String model = _defaultModel,
  }) async {
    final prompt = _buildStudyTacticsPrompt(
      className: className,
      testTopic: testTopic,
      currentScore: currentScore,
      targetScore: targetScore,
    );

    try {
      final response = await _dio.post(
        '/chat/completions',
        options: Options(headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        }),
        data: jsonEncode({
          'model': model,
          'temperature': 0.7,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert tutor who provides specific, actionable study tactics to help students improve their test scores.'
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;
      final content = choices != null && choices.isNotEmpty
          ? choices.first['message']['content'] as String? ?? ''
          : '';
      return content.isNotEmpty
          ? content
          : 'Unable to generate study tactics right now.';
    } on DioException catch (e) {
      final msg = e.response?.data is Map<String, dynamic>
          ? (e.response!.data['error']?['message'] ?? e.message)
          : e.message;
      return 'OpenAI error: $msg';
    } catch (e) {
      return 'Error generating study tactics: $e';
    }
  }

  String _buildStudyPlanPrompt({
    required String className,
    required List<String> units,
  }) {
    final unitsList = units.where((u) => u.trim().isNotEmpty).toList();
    return [
      'Create a concise, realistic 2-3 week study plan for the class: "$className".',
      'Break the plan by unit and then day, with actionable tasks (30-60 minutes each).',
      'Use the following units:',
      ...unitsList.map((u) => '- $u'),
      'Format: Markdown with headings per unit, then bullet tasks per day. Include brief goals and a weekly checkpoint.'
    ].join('\n');
  }

  String _buildStudyTacticsPrompt({
    required String className,
    required String testTopic,
    required int currentScore,
    required int targetScore,
  }) {
    return [
      'Help me improve my test score in $className.',
      'Topic/Test: $testTopic',
      'Current Score: $currentScore%',
      'Target Score: $targetScore%',
      '',
      'Provide specific, actionable study tactics to improve from $currentScore% to $targetScore%.',
      'Include:',
      '1. Key concepts to review',
      '2. Specific study methods',
      '3. Practice strategies',
      '4. Time management tips',
      '5. Common mistakes to avoid',
      '',
      'Keep it concise but practical - focus on what will make the biggest impact.'
    ].join('\n');
  }
}

final openAIServiceProvider = Provider<OpenAIService>((ref) {
  return OpenAIService();
});


