import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';
import 'package:client/core/utils/color_utils.dart';
import 'package:client/models/color_model.dart';

class ApiConstants {
  ApiService apiService = ApiService();

  Future<List<ColorModel>> getColors() async {
    final response = await apiService.get(ApiEndpoints.colors);
    // print('response.data: ${response.data}');
    try {
      final data = ColorsResponse.fromJson(response.data);
      // print('data: $data');
      return data.colors
          .map(
            (e) => ColorModel(
              koName: e.colorName,
              enName: "",
              colorCode: hexToInt(e.hexValue),
            ),
          )
          .toList();
    } catch (e) {
      // print('error: $e');
      throw Exception(e);
    }
  }
}


// [{"id":1,"title":"스마트폰","parentId":null,"depth":0},{"id":2,"title":"지갑","parentId":null,"depth":0},{"id":3,"title":"이어폰","parentId":null,"depth":0},{"id":4,"title":"시계","parentId":null,"depth":0},{"id":5,"title":"악세사리","parentId":null,"depth":0},{"id":6,"title":"기타","parentId":null,"depth":0},{"id":7,"title":"삼성","parentId":1,"depth":1},{"id":8,"title":"애플","parentId":1,"depth":1},{"id":9,"title":"S23 이상","parentId":7,"depth":2},{"id":10,"title":"S22 이하","parentId":7,"depth":2},{"id":11,"title":"Z폴드","parentId":7,"depth":2},{"id":12,"title":"Z플립","parentId":7,"depth":2},{"id":13,"title":"기타","parentId":7,"depth":2},{"id":14,"title":"12 이하","parentId":8,"depth":2},{"id":15,"title":"13~15","parentId":8,"depth":2},{"id":16,"title":"16","parentId":8,"depth":2},{"id":17,"title":"pro","parentId":8,"depth":2}]
// 이런 형태의 데이터를 