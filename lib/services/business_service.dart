import 'package:loyaltycustomer/models/business.dart';
import 'package:loyaltycustomer/services/api_service.dart';

// [ADDED] Business service for fetching business data
class BusinessService {
  final ApiService _apiService;

  BusinessService(this._apiService);

  Future<List<Business>> fetchBusinesses(String deviceId) async {
    final dynamic data = await _apiService.get('/api/v1/business/$deviceId');
    if (data is List) {
      return data.map((json) => Business.fromJson(json)).toList();
    }
    return [];
  }
}
