import 'package:client/routes/app_routes.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<App> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 라우팅 예제',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // onGenerateRoute 사용 (더 유연한 라우팅)
      onGenerateRoute: (settings) {
        final route = AppRoutes.routes.firstWhere(
          (r) => r.path == settings.name,
          orElse: () => AppRoute(
            // 404 페이지 라우트 -> 추후 404 페이지 제작
            path: '/404',
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('404 - 페이지를 찾을 수 없습니다')),
              body: const Center(child: Text('요청하신 페이지를 찾을 수 없습니다.')),
            ),
          ),
        );

        if (route.requireAuth) {
          // 추후 로그인 인증 기능 구현 필요
        }

        return MaterialPageRoute(
          builder: route.builder, // 라우트 페이지 빌더
          settings: settings, // 라우트 설정
        );
      },
    );
  }
}
