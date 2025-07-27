import 'package:client/pages/about_page.dart';
import 'package:client/pages/home_page.dart';
import 'package:client/pages/profile_page.dart';
import 'package:client/pages/item_list_page.dart';
import 'package:client/pages/test/autocomplete_test_page.dart';
// import 'package:client/templates/home_templates.dart';
import 'package:flutter/material.dart';

class AppRoute {
  final String path; // 라우트 경로
  final WidgetBuilder builder; // 라우트 페이지 빌더
  final bool requireAuth; // 로그인 인증 필요 여부

  const AppRoute({
    // 생성자
    required this.path,
    required this.builder,
    this.requireAuth = false,
  });
}

class AppRoutes {
  static final List<AppRoute> routes = [
    AppRoute(
      path: '/',
      builder: (context) => const HomePage(),
      // builder: (context) => const SearchPage(),
      requireAuth: false,
    ),
    AppRoute(
      path: '/autocomplete-test',
      builder: (context) => const AutocompleteTestPage(),
      requireAuth: false,
    ),
  ];
}
