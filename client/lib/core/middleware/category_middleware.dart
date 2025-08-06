import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:client/core/providers/category_provider.dart';

class CategoryMiddleware {
  // 카테고리 데이터가 필요한 라우트 목록
  static const List<String> _routesRequiringCategories = [
    '/',
    '/item-report',
    '/search-category',
    // 여기에 카테고리 데이터가 필요한 라우트들을 추가
  ];

  /// 라우트가 카테고리 데이터를 필요로 하는지 확인
  static bool requiresCategories(String routeName) {
    return _routesRequiringCategories.contains(routeName);
  }

  /// 카테고리 데이터가 필요한 라우트에 대한 미들웨어 처리
  static Future<bool> handleRoute(
    BuildContext context,
    String routeName,
  ) async {
    if (!requiresCategories(routeName)) {
      return true; // 카테고리 데이터가 필요하지 않으면 통과
    }

    final categoryProvider = context.read<CategoryProvider>();

    // 이미 데이터가 있으면 통과
    if (categoryProvider.hasData) {
      return true;
    }

    // 데이터가 없으면 로드 시도
    try {
      await categoryProvider.loadCategories();
      return true;
    } catch (e) {
      print('카테고리 데이터 로드 실패: $e');
      // 에러 발생 시에도 라우트는 통과 (UI에서 에러 처리)
      return true;
    }
  }

  /// 새로운 라우트를 카테고리 필요 목록에 추가
  static void addRouteRequiringCategories(String routeName) {
    if (!_routesRequiringCategories.contains(routeName)) {
      _routesRequiringCategories.add(routeName);
    }
  }

  /// 라우트를 카테고리 필요 목록에서 제거
  static void removeRouteRequiringCategories(String routeName) {
    _routesRequiringCategories.remove(routeName);
  }
}
