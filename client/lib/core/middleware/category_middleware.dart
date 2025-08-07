import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/providers/search_provider.dart';

class CategoryMiddleware {
  // 카테고리 데이터가 필요한 라우트 목록
  static const List<String> _routesRequiringCategories = [
    '/',
    '/item-report',
    '/search-category',
    // 여기에 카테고리 데이터가 필요한 라우트들을 추가
  ];

  static const List<String> _routesRequiringSearchReset = ['/'];

  /// 라우트가 카테고리 데이터를 필요로 하는지 확인
  static bool requiresCategories(String routeName) {
    return _routesRequiringCategories.contains(routeName);
  }

  static bool requiresSearchReset(String routeName) {
    return _routesRequiringSearchReset.contains(routeName);
  }

  /// 카테고리 데이터가 필요한 라우트에 대한 미들웨어 처리
  static Future<bool> handleRoute(
    BuildContext context,
    String routeName,
  ) async {
    print('🔍 CategoryMiddleware - 라우트 처리: $routeName');

    // SearchProvider 초기화가 필요한 라우트인지 확인
    if (requiresSearchReset(routeName)) {
      print('  - SearchProvider 초기화 실행');
      final searchProvider = context.read<SearchProvider>();
      searchProvider.clearAllSearchConditions();
    }

    // 카테고리가 필요한 라우트인지 확인
    if (requiresCategories(routeName)) {
      print('  - 카테고리 데이터 로드 확인');
      final categoryProvider = context.read<CategoryProvider>();

      // 카테고리 데이터가 로드되지 않았다면 로드
      if (categoryProvider.categories.isEmpty && !categoryProvider.isLoading) {
        print('  - 카테고리 데이터 로드 시작');
        await categoryProvider.loadCategories();
        print('  - 카테고리 데이터 로드 완료');
      }
    }

    return true;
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

  static void addRouteRequiringSearchReset(String routeName) {
    if (!_routesRequiringSearchReset.contains(routeName)) {
      _routesRequiringSearchReset.add(routeName);
    }
  }

  static void removeRouteRequiringSearchReset(String routeName) {
    _routesRequiringSearchReset.remove(routeName);
  }
}
