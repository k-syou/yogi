import 'package:flutter/material.dart';

// 라우팅 사용법 예제들을 보여주는 위젯
class RoutingExamples extends StatelessWidget {
  const RoutingExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('라우팅 예제들'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Flutter 라우팅 방법들',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 1. Named Route 사용
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/about');
              },
              child: const Text('1. Named Route로 이동 (pushNamed)'),
            ),
            const SizedBox(height: 10),

            // 2. pushReplacementNamed 사용 (현재 페이지를 대체)
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/profile');
              },
              child: const Text('2. 현재 페이지를 대체하여 이동 (pushReplacementNamed)'),
            ),
            const SizedBox(height: 10),

            // 3. pushNamedAndRemoveUntil 사용 (스택을 모두 제거하고 이동)
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false, // 모든 이전 라우트 제거
                );
              },
              child: const Text('3. 모든 페이지를 제거하고 홈으로 이동'),
            ),
            const SizedBox(height: 10),

            // 4. MaterialPageRoute 직접 사용
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/about');
              },
              child: const Text('4. Named Route로 About 페이지 이동'),
            ),
            const SizedBox(height: 10),

            // 5. 데이터와 함께 라우팅
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: {'id': 123, 'title': '상세 페이지'},
                );
              },
              child: const Text('5. 데이터와 함께 라우팅'),
            ),
            const SizedBox(height: 10),

            // 6. 결과를 받는 라우팅
            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.pushNamed(context, '/selection');
                if (result != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('선택된 값: $result')));
                }
              },
              child: const Text('6. 결과를 받는 라우팅'),
            ),
            const SizedBox(height: 20),

            const Text(
              '라우팅 팁:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              '• pushNamed: 새 페이지를 스택에 추가\n'
              '• pushReplacementNamed: 현재 페이지를 새 페이지로 대체\n'
              '• pushNamedAndRemoveUntil: 조건에 따라 이전 페이지들을 제거\n'
              '• pop: 이전 페이지로 돌아가기\n'
              '• popUntil: 특정 조건까지 페이지들을 제거',
            ),
          ],
        ),
      ),
    );
  }
}

// 데이터를 받는 상세 페이지 예제
class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final id = args?['id'] ?? 'N/A';
    final title = args?['title'] ?? '제목 없음';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ID: $id', style: const TextStyle(fontSize: 20)),
            Text('제목: $title', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('뒤로 가기'),
            ),
          ],
        ),
      ),
    );
  }
}

// 결과를 반환하는 선택 페이지 예제
class SelectionPage extends StatelessWidget {
  const SelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('선택 페이지'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('옵션을 선택하세요:', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, '옵션 A'),
              child: const Text('옵션 A'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, '옵션 B'),
              child: const Text('옵션 B'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, '옵션 C'),
              child: const Text('옵션 C'),
            ),
          ],
        ),
      ),
    );
  }
}
