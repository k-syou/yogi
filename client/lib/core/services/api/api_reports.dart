import 'dart:io';
import 'package:client/core/constants/api_endpoints.dart';
import 'package:client/core/services/api_service.dart';

class ApiReports {
  final ApiService _apiService = ApiService();

  /// 분실물 신고 저장 API
  ///
  /// [categoryId] - 선택된 최하위 카테고리 ID
  /// [description] - 분실물 설명
  /// [colorIds] - 선택된 색상 ID 리스트 (현재는 빈 리스트)
  /// [images] - 선택된 색상 ID 리스트 (현재는 빈 리스트)
  ///
  /// Returns: API 응답 데이터
  Future<Map<String, dynamic>> saveItemReport({
    required int categoryId,
    required String description,
    required List<int> colorIds,
    required List<File> images,
  }) async {
    try {
      // FormData 생성
      final formData = await _createFormData(
        categoryId: categoryId,
        description: description,
        colorIds: colorIds,
        images: images,
      );

      // API 요청
      final response = await _apiService.post(
        ApiEndpoints.reportItem,
        data: formData,
      );

      // 응답 데이터 반환
      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('분실물 신고 저장 실패: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('분실물 신고 저장 실패: $e');
    }
  }

  /// FormData 생성 메서드
  Future<Map<String, dynamic>> _createFormData({
    required int categoryId,
    required String description,
    required List<int> colorIds,
    required List<File> images,
  }) async {
    final Map<String, dynamic> formData = {};

    // 카테고리 ID 추가
    formData['categoryId'] = categoryId.toString();

    // 설명 추가
    formData['description'] = description;

    // 색상 ID 리스트 추가 (JSON 문자열로 변환)
    formData['colorIds'] = colorIds.map((id) => id.toString()).toList();

    // 이미지 파일들 추가
    for (int i = 0; i < images.length; i++) {
      final file = images[i];
      final fileName = 'image_$i.jpg';

      // 파일을 바이트로 읽어서 base64로 인코딩하거나
      // multipart/form-data로 전송할 수 있도록 처리
      formData['images[$i]'] = {'file': file, 'fileName': fileName};
    }

    return formData;
  }

  /// 이미지 파일을 multipart/form-data로 전송하기 위한 헬퍼 메서드
  Future<Map<String, dynamic>> _createMultipartFormData({
    required int categoryId,
    required String description,
    required List<int> colorIds,
    required List<File> images,
  }) async {
    // multipart/form-data 생성을 위한 패키지가 필요할 수 있습니다
    // http 패키지의 MultipartRequest를 사용하거나
    // dio 패키지의 FormData를 사용할 수 있습니다

    final Map<String, dynamic> formData = {};

    // 기본 데이터
    formData['categoryId'] = categoryId;
    formData['description'] = description;
    formData['colorIds'] = colorIds;

    // 이미지 파일들은 별도로 처리
    formData['images'] = images;

    return formData;
  }
}
