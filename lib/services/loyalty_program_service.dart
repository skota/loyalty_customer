import 'package:loyaltycustomer/models/loyalty_program.dart';
import 'package:loyaltycustomer/services/api_service.dart';

class LoyaltyProgramService {
  final ApiService _apiService;

  LoyaltyProgramService(this._apiService);

  Future<List<LoyaltyProgram>> fetchLoyaltyPrograms(String deviceId) async {
    final dynamic data = await _apiService.get('/api/v1/loyalty_programs/$deviceId');
    if (data is List) {
      return data.map((json) => LoyaltyProgram.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> joinProgram(String deviceId, String programId) async {
    await _apiService.post('/api/v1/join', {
      "join": {
        "device_id": deviceId,
        "loyalty_program_id": programId,
      },
    });
  }
}
