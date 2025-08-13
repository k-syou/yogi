import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';

class ApiPickup {
  final ApiService _apiService = ApiService();

  Future<bool> pickupItem(int itemId) async {
    final response = await _apiService.post(
      ApiEndpoints.itemPickup.replaceAll('{itemId}', itemId.toString()),
    );
    print("ApiPickup pickupItem $response");
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> cancelPickup(int itemId) async {
    final response = await _apiService.post(
      ApiEndpoints.itemPickupCancel.replaceAll('{itemId}', itemId.toString()),
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to cancel pickup');
    }
  }

  Future<bool> pickupComplete(int itemId) async {
    final response = await _apiService.post(
      ApiEndpoints.itemPickupComplete.replaceAll('{itemId}', itemId.toString()),
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
}
