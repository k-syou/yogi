import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';

class ApiPickup {
  final ApiService _apiService = ApiService();

  Future<void> pickupItem(int itemId) async {
    final response = await _apiService.post(
      ApiEndpoints.itemPickup.replaceAll('{itemId}', itemId.toString()),
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to pickup item');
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

  Future<void> pickupComplete(int itemId) async {
    final response = await _apiService.post(
      ApiEndpoints.itemPickupComplete.replaceAll('{itemId}', itemId.toString()),
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to complete pickup');
    }
  }
}
