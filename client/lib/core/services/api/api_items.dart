// import 'dart:convert';

import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';
import 'package:client/models/item_model.dart';

class ApiItems {
  final ApiService _apiService = ApiService();

  Future<List<ItemModel>> getItemListLatest() async {
    final response = await _apiService.get(ApiEndpoints.itemListLatest);
    // print(response.data);
    if (response.statusCode == 200 && response.data != null) {
      final jsonData = response.data as Map<String, dynamic>;
      final data = jsonData['data'] as List<dynamic>;
      // print(data);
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
      final jsonData = response.data as Map<String, dynamic>;
      final data = jsonData['data'] as Map<String, dynamic>;
      return ItemModel.fromJson(data);
    } else {
      throw Exception('Failed to load item detail');
    }
  }

  Future<List<ItemModel>> getItemSearch(ItemSearchRequest request) async {
    final queryParams = request.toJson();
    print("ApiItems getItemSearch");
    print('검색 파라미터: $queryParams');
    print('검색 URL: ${ApiEndpoints.itemSearch}');

    final response = await _apiService.get(
      ApiEndpoints.itemSearch,
      queryParameters: queryParams,
    );
    if (response.statusCode == 200 && response.data != null) {
      final jsonData = response.data as Map<String, dynamic>;
      // print(jsonData);
      final data = jsonData['data']['items'] as List<dynamic>;
      return data.map((e) => ItemModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load item search');
    }
  }
}
