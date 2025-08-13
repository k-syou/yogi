import 'package:client/core/constants/api_endpoints.dart';
import 'package:dio/dio.dart';

/// API 요청 및 에러 처리를 담당하는 공통 서비스 클래스입니다.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  late final Dio dio;

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.path,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // 요청/응답 로깅을 위한 인터셉터 추가
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('1. API 요청: ${options.method} ${options.uri}');
          print('- Base URL: ${options.baseUrl}');
          print('- Path: ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          print(
            '2-1 API 응답: ${response.statusCode} ${response.requestOptions.uri}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          print('2-2 API 에러: ${error.requestOptions.uri} - ${error.message}');
          handler.next(error);
        },
      ),
    );

    print('0. ApiService 초기화 - baseUrl: ${ApiEndpoints.path}');
  }

  /// GET 요청
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    print('1. GET 요청 시작:');
    print('  - path: $path');
    print('  - 전체 URL: ${ApiEndpoints.path}$path');
    print('  - queryParameters: $queryParameters');

    try {
      final response = await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      print('2-1 GET 요청 성공: ${response.statusCode}');
      return response;
    } catch (e) {
      print('2-2 GET 요청 실패: $e');
      throw _handleError(e);
    }
  }

  /// POST 요청
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT 요청
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE 요청
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// 에러를 일관적으로 처리하는 메서드
  Exception _handleError(dynamic error) {
    print('1. API 에러 상세 정보:');
    print('  - 에러 타입: ${error.runtimeType}');

    if (error is DioException) {
      print('  - DioException 타입: ${error.type}');
      print('  - 에러 메시지: ${error.message}');
      print('  - 응답 상태 코드: ${error.response?.statusCode}');
      print('  - 응답 데이터: ${error.response?.data}');
      print('  - 요청 URL: ${error.requestOptions.uri}');

      // Dio에서 발생한 에러 처리
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return Exception('네트워크 연결이 원활하지 않습니다. (${error.type})');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;
          return Exception('서버 오류: $statusCode - $responseData');
        case DioExceptionType.cancel:
          return Exception('요청이 취소되었습니다.');
        case DioExceptionType.connectionError:
          return Exception('연결 오류가 발생했습니다. (${error.message})');
        case DioExceptionType.unknown:
          return Exception('알 수 없는 Dio 오류: ${error.message}');
        case DioExceptionType.badCertificate:
          return Exception('인증서 오류가 발생했습니다.');
        default:
          return Exception('Dio 오류 (${error.type}): ${error.message}');
      }
    } else {
      // 기타 예외 처리
      print('  - 일반 예외: $error');
      return Exception('예상치 못한 오류가 발생했습니다: $error');
    }
  }
}
