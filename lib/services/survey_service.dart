// import 'dart:convert';
import 'package:loyaltycustomer/models/survey.dart';
import 'package:loyaltycustomer/services/api_service.dart';

class SurveyService {
  static final ApiService _apiService = ApiService();

  static Future<List<Survey>> fetchSurveys(String deviceId) async {
    final dynamic data = await _apiService.get('/api/v1/surveys/$deviceId');
    if (data is List) {
      return data.map((json) => Survey.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> respondToSurvey({
    required int rating,
    required String feedback,
    required String deviceId,
    required String surveyId,
  }) async {
    await _apiService.post('/api/v1/surveys/respond', {
      'survey_response': {
        'rating': rating,
        'feedback': feedback,
        'device_id': deviceId,
        'survey_id': surveyId,
      },
    });
  }
}
