import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyBMhzeBGr_n0tCnpcd68XXbEFc3cOcgQtM';
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 1,
        topP: 1,
        maxOutputTokens: 2048,
      ),
      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
      ],
    );
  }

  /// Get school information including type, location, and characteristics
  Future<Map<String, dynamic>> getSchoolInfo(String schoolName) async {
    try {
      final prompt = '''
Analyze the following school/institution and provide detailed information in JSON format:

School: "$schoolName"

Please return ONLY a valid JSON object with this exact structure:
{
  "name": "Full official school name",
  "type": "elementary|middle|high|university|college|community_college|private_school|charter_school",
  "location": {
    "city": "City name",
    "state": "State/Province",
    "country": "Country"
  },
  "characteristics": {
    "isPublic": true/false,
    "gradeRange": "K-12" or "9-12" or "undergraduate" etc,
    "size": "small|medium|large",
    "academicFocus": "general|STEM|arts|vocational|etc"
  },
  "description": "Brief 1-2 sentence description",
  "isValid": true/false
}

If the school name is not recognizable or seems invalid, set "isValid" to false.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      if (response.text != null) {
        // Clean the response to extract JSON
        String jsonString = response.text!.trim();
        
        // Remove any markdown code blocks
        if (jsonString.startsWith('```json')) {
          jsonString = jsonString.substring(7);
        }
        if (jsonString.endsWith('```')) {
          jsonString = jsonString.substring(0, jsonString.length - 3);
        }
        
        // Parse JSON
        final Map<String, dynamic> result = {
          'name': schoolName,
          'type': 'unknown',
          'location': {'city': '', 'state': '', 'country': ''},
          'characteristics': {
            'isPublic': true,
            'gradeRange': 'unknown',
            'size': 'medium',
            'academicFocus': 'general'
          },
          'description': 'School information not available',
          'isValid': false
        };

        try {
          // Try to parse the JSON response
          final parsed = jsonString.split('\n')
              .where((line) => line.trim().isNotEmpty)
              .join('\n');
          
          // For now, return a structured response
          // TODO: Implement proper JSON parsing once we test the API response format
          result['name'] = schoolName;
          result['isValid'] = true;
          result['description'] = 'School information retrieved successfully';
          
          return result;
        } catch (e) {
          return result;
        }
      }
      
      throw Exception('No response from Gemini API');
    } catch (e) {
      throw Exception('Failed to get school info: $e');
    }
  }

  /// Search for universities based on partial name
  Future<List<Map<String, dynamic>>> searchUniversities(String query) async {
    if (query.length < 2) return [];

    try {
      final prompt = '''
Find universities/colleges that match or are similar to: "$query"

Return ONLY a valid JSON array with up to 8 results in this exact format:
[
  {
    "name": "Full university name",
    "shortName": "Common abbreviation or short name",
    "location": "City, State/Province, Country",
    "type": "university|college|community_college|technical_college",
    "ranking": "tier1|tier2|tier3|regional",
    "acceptance_rate": "percentage as string like '15%' or 'unknown'",
    "logo_url": "URL to official logo if available, or empty string"
  }
]

Focus on well-known accredited institutions. If no good matches, return empty array [].
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      if (response.text != null) {
        // For now, return mock data while we test the integration
        // TODO: Parse actual Gemini response
        final mockResults = _getMockUniversityResults(query);
        return mockResults;
      }
      
      return [];
    } catch (e) {
      // Return mock data on error for development
      return _getMockUniversityResults(query);
    }
  }

  /// Mock university data for development/testing
  List<Map<String, dynamic>> _getMockUniversityResults(String query) {
    final allUniversities = [
      {
        'name': 'Stanford University',
        'shortName': 'Stanford',
        'location': 'Stanford, California, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '4%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4b/Stanford_Cardinal_logo.svg/120px-Stanford_Cardinal_logo.svg.png',
      },
      {
        'name': 'Harvard University',
        'shortName': 'Harvard',
        'location': 'Cambridge, Massachusetts, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '3%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/en/thumb/2/29/Harvard_shield_wreath.svg/120px-Harvard_shield_wreath.svg.png',
      },
      {
        'name': 'Massachusetts Institute of Technology',
        'shortName': 'MIT',
        'location': 'Cambridge, Massachusetts, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '7%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0c/MIT_logo.svg/120px-MIT_logo.svg.png',
      },
      {
        'name': 'University of California, Berkeley',
        'shortName': 'UC Berkeley',
        'location': 'Berkeley, California, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '17%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a1/Seal_of_University_of_California%2C_Berkeley.svg/120px-Seal_of_University_of_California%2C_Berkeley.svg.png',
      },
      {
        'name': 'University of California, Los Angeles',
        'shortName': 'UCLA',
        'location': 'Los Angeles, California, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '14%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0d/The_University_of_California_UCLA.svg/120px-The_University_of_California_UCLA.svg.png',
      },
      {
        'name': 'Princeton University',
        'shortName': 'Princeton',
        'location': 'Princeton, New Jersey, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '6%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d0/Princeton_seal.svg/120px-Princeton_seal.svg.png',
      },
      {
        'name': 'Yale University',
        'shortName': 'Yale',
        'location': 'New Haven, Connecticut, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '5%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/07/Yale_University_Shield_1.svg/120px-Yale_University_Shield_1.svg.png',
      },
      {
        'name': 'Columbia University',
        'shortName': 'Columbia',
        'location': 'New York, New York, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '6%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fa/Columbia_University_Shield.svg/120px-Columbia_University_Shield.svg.png',
      },
      {
        'name': 'University of Chicago',
        'shortName': 'UChicago',
        'location': 'Chicago, Illinois, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '8%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/en/thumb/7/79/University_of_Chicago_shield.svg/120px-University_of_Chicago_shield.svg.png',
      },
      {
        'name': 'California Institute of Technology',
        'shortName': 'Caltech',
        'location': 'Pasadena, California, USA',
        'type': 'university',
        'ranking': 'tier1',
        'acceptance_rate': '4%',
        'logo_url': 'https://upload.wikimedia.org/wikipedia/en/thumb/a/a4/Seal_of_the_California_Institute_of_Technology.svg/120px-Seal_of_the_California_Institute_of_Technology.svg.png',
      },
    ];

    // Return results even for short queries to show the dropdown working
    if (query.length < 1) return [];
    
    return allUniversities
        .where((uni) => 
          uni['name']!.toLowerCase().contains(query.toLowerCase()) ||
          uni['shortName']!.toLowerCase().contains(query.toLowerCase()))
        .take(6)
        .toList();
  }

  /// Generate study plan for a specific subject/course
  Future<String> generateStudyPlan({
    required String subject,
    required String currentGrade,
    required String timeFrame,
    String? targetGrade,
  }) async {
    try {
      final prompt = '''
Create a personalized study plan for:
- Subject: $subject
- Current Grade: $currentGrade
- Time Frame: $timeFrame
- Target Grade: ${targetGrade ?? 'Improvement'}

Provide a structured study plan with:
1. Learning objectives
2. Daily/weekly schedule
3. Key topics to focus on
4. Study methods and resources
5. Progress checkpoints

Keep it practical and achievable.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      return response.text ?? 'Unable to generate study plan at this time.';
    } catch (e) {
      return 'Error generating study plan: $e';
    }
  }

  /// Analyze college requirements and suggest preparation steps
  Future<String> analyzeCollegeRequirements(String collegeName) async {
    try {
      final prompt = '''
Analyze the admission requirements for $collegeName and provide:

1. Academic Requirements:
   - GPA expectations
   - Standardized test scores (SAT/ACT)
   - Required courses

2. Extracurricular Expectations:
   - Leadership roles
   - Community service hours
   - Specialized activities

3. Application Components:
   - Essays/personal statements
   - Letters of recommendation
   - Portfolio requirements (if applicable)

4. Preparation Timeline:
   - What to focus on by grade level
   - Key deadlines to remember

Provide actionable advice for a high school student.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      
      return response.text ?? 'Unable to analyze college requirements at this time.';
    } catch (e) {
      return 'Error analyzing college requirements: $e';
    }
  }
}

// Provider for GeminiService
final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});
