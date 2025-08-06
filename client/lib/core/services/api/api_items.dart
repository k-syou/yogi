import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';
import 'package:client/models/item_model.dart';

class ApiItems {
  final ApiService _apiService = ApiService();

  Future<List<ItemModel>> getItemListLatest() async {
    final response = await _apiService.get(ApiEndpoints.itemListLatest);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data.data as List<dynamic>;
      return data.map((e) => ItemModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load item list');
    }
  }

  Future<ItemModel> getItemDetail(int itemId) async {
    final response = await _apiService.get(
      ApiEndpoints.itemDetail.replaceAll('{itemId}', itemId.toString()),
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data.data as Map<String, dynamic>;
      return ItemModel.fromJson(data);
    } else {
      throw Exception('Failed to load item detail');
    }
  }

  Future<List<ItemModel>> getItemSearch(ItemSearchRequest request) async {
    final response = await _apiService.get(
      ApiEndpoints.itemSearch,
      queryParameters: request.toJson(),
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data.data as List<dynamic>;
      return data.map((e) => ItemModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load item search');
    }
  }
}
