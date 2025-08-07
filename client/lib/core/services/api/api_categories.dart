import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';
import 'package:client/models/category_model.dart';

class ApiCategories {
  ApiService apiService = ApiService();

  Future<List<CategoryModel>> getCategories() async {
    final response = await apiService.get(ApiEndpoints.categories);
    // print(response.data);
    try {
      final jsonData = response.data as Map<String, dynamic>;
      final data = jsonData['data'] as List<dynamic>;
      // print("categories: $data");
      return data
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(e);
    }
  }
}
