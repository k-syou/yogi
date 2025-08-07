import 'package:client/core/services/autocomplete_service.dart';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/providers/search_provider.dart';
import 'package:client/core/middleware/category_middleware.dart';
import 'package:client/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AutocompleteService.instance.initialize();

  // 앱 시작 시 카테고리 데이터 로드
  final categoryProvider = CategoryProvider();
  await categoryProvider.loadCategories();

  runApp(App(categoryProvider: categoryProvider));
}

class App extends StatelessWidget {
  final CategoryProvider categoryProvider;

  const App({super.key, required this.categoryProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: categoryProvider),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: MaterialApp(
        title: '여기있자나',
        theme: ThemeData(useMaterial3: true),
        // 한국어 로케일 설정
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ko', 'KR'), // 한국어
          Locale('en', 'US'), // 영어
        ],
        locale: const Locale('ko', 'KR'), // 기본 언어를 한국어로 설정
        // onGenerateRoute 사용 (더 유연한 라우팅)
        onGenerateRoute: (settings) {
          // print('라우트 요청: ${settings.name}');
          // print('등록된 라우트들: ${AppRoutes.routes.map((r) => r.path).toList()}');

          final route = AppRoutes.routes.firstWhere(
            (r) => r.path == settings.name,
            orElse: () {
              // print('라우트를 찾을 수 없음: ${settings.name}');
              return AppRoute(
                // 404 페이지 라우트 -> 추후 404 페이지 제작
                path: '/404',
                builder: (context) => Scaffold(
                  appBar: AppBar(title: const Text('404 - 페이지를 찾을 수 없습니다')),
                  body: const Center(child: Text('요청하신 페이지를 찾을 수 없습니다.')),
                ),
              );
            },
          );

          if (route.requireAuth) {
            // 추후 로그인 인증 기능 구현 필요
          }

          // 카테고리 미들웨어 처리
          return MaterialPageRoute(
            builder: (context) {
              // 미들웨어 처리
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (context.mounted) {
                  await CategoryMiddleware.handleRoute(
                    context,
                    settings.name ?? '',
                  );
                }
              });

              return route.builder(context); // 라우트 페이지 빌더
            },
            settings: settings, // 라우트 설정
          );
        },
      ),
    );
  }
}
