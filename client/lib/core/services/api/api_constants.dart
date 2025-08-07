import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';
import 'package:client/core/utils/color_utils.dart';
import 'package:client/models/color_model.dart';
import 'package:client/models/keyword_model.dart';

class ApiConstants {
  ApiService apiService = ApiService();

  Future<List<ColorModel>> getColors() async {
    final response = await apiService.get(ApiEndpoints.colors);
    // print('response.data: ${response.data}');
    try {
      final jsonData = response.data as Map<String, dynamic>;
      final data = jsonData['data'] as List<dynamic>;
      // print('data: $data');
      return data
          .map(
            (e) => ColorModel(
              koName: e['colorName'],
              enName: "",
              colorCode: hexToInt(e['hexValue']),
            ),
          )
          .toList();
    } catch (e) {
      // print('error: $e');
      throw Exception(e);
    }
  }

  Future<List<KeywordModel>> getRecommendKeywords() async {
    final response = await apiService.get(ApiEndpoints.recommendKeywords);
    // print('response.data: ${response.data}');
    try {
      final jsonData = response.data as Map<String, dynamic>;
      final data = jsonData['data'] as List<dynamic>;
      // print('api_constants.dart getRecommendKeywords data: $data');
      return data.map((e) => KeywordModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception(e);
    }
  }
}
