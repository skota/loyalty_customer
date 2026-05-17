import 'package:loyaltycustomer/models/purchase.dart';
import 'package:loyaltycustomer/services/api_service.dart';

// [ADDED] Purchase service for fetching purchase data
class PurchaseService {
  final ApiService _apiService;

  PurchaseService(this._apiService);

  Future<List<Purchase>> fetchPurchases(String deviceId) async {
    final dynamic data = await _apiService.get('/api/v1/purchases/$deviceId');
    if (data is List) {
      return data.map((json) => Purchase.fromJson(json)).toList();
    }
    return [];
  }
}
