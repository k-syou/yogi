import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryItem {
  final String term;
  final int frequency;
  final DateTime lastSearched;

  SearchHistoryItem({
    required this.term,
    required this.frequency,
    required this.lastSearched,
  });

  Map<String, dynamic> toJson() {
    return {
      'term': term,
      'frequency': frequency,
      'lastSearched': lastSearched.millisecondsSinceEpoch,
    };
  }

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      term: json['term'],
      frequency: json['frequency'],
      lastSearched: DateTime.fromMillisecondsSinceEpoch(json['lastSearched']),
    );
  }
}

class SearchHistoryService {
  static const String _key = 'search_history';
  static const int _maxHistoryCount = 10;

  // 검색어 추가
  static Future<void> addSearchTerm(String term) async {
    final prefs = await SharedPreferences.getInstance();
    List<SearchHistoryItem> history = await getSearchHistoryItems();

    // 기존 검색어 찾기
    int existingIndex = history.indexWhere((item) => item.term == term);

    if (existingIndex != -1) {
      // 기존 검색어: 빈도수 증가, 최근 검색 시간 업데이트
      SearchHistoryItem existing = history[existingIndex];
      history[existingIndex] = SearchHistoryItem(
        term: existing.term,
        frequency: existing.frequency + 1,
        lastSearched: DateTime.now(),
      );
    } else {
      // 새로운 검색어: 맨 앞에 추가
      history.insert(
        0,
        SearchHistoryItem(
          term: term,
          frequency: 1,
          lastSearched: DateTime.now(),
        ),
      );
    }

    // 최대 개수 제한 (빈도수가 낮고 오래된 것부터 삭제)
    if (history.length > _maxHistoryCount) {
      // 빈도수 오름차순, 같은 빈도수면 오래된 것 우선
      history.sort((a, b) {
        if (a.frequency != b.frequency) {
          return a.frequency.compareTo(b.frequency); // 빈도수 낮은 것 우선
        }
        return a.lastSearched.compareTo(b.lastSearched); // 오래된 것 우선
      });

      // 뒤에서부터 삭제 (빈도수 낮고 오래된 것들)
      history = history.take(_maxHistoryCount).toList();
    }

    // JSON으로 변환하여 저장
    List<String> jsonList = history
        .map((item) => jsonEncode(item.toJson()))
        .toList();

    await prefs.setStringList(_key, jsonList);
  }

  // 검색 기록 가져오기 (최신순으로 정렬)
  static Future<List<String>> getSearchHistory() async {
    List<SearchHistoryItem> items = await getSearchHistoryItems();

    // 최근 검색 시간 기준으로 내림차순 정렬 (최신순)
    items.sort((a, b) => b.lastSearched.compareTo(a.lastSearched));

    return items.map((item) => item.term).toList();
  }

  // 검색 기록 아이템들 가져오기
  static Future<List<SearchHistoryItem>> getSearchHistoryItems() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> jsonList = prefs.getStringList(_key) ?? [];

    List<SearchHistoryItem> items = [];
    for (String jsonString in jsonList) {
      try {
        Map<String, dynamic> json = jsonDecode(jsonString);
        items.add(SearchHistoryItem.fromJson(json));
      } catch (e) {
        print('JSON 파싱 오류: $e');
        continue;
      }
    }

    return items;
  }

  // 검색 기록 삭제
  static Future<void> removeSearchTerm(String term) async {
    final prefs = await SharedPreferences.getInstance();
    List<SearchHistoryItem> history = await getSearchHistoryItems();

    history.removeWhere((item) => item.term == term);

    // JSON으로 변환하여 저장
    List<String> jsonList = history
        .map((item) => jsonEncode(item.toJson()))
        .toList();

    await prefs.setStringList(_key, jsonList);
  }

  // 전체 검색 기록 삭제
  static Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  // 검색어 빈도수 가져오기
  static Future<int> getSearchFrequency(String term) async {
    List<SearchHistoryItem> history = await getSearchHistoryItems();
    SearchHistoryItem? item = history.firstWhere(
      (item) => item.term == term,
      orElse: () => SearchHistoryItem(
        term: '',
        frequency: 0,
        lastSearched: DateTime.now(),
      ),
    );
    return item.frequency;
  }

  // 디버그용: 전체 검색 기록 정보 출력
  static Future<void> printSearchHistory() async {
    List<SearchHistoryItem> items = await getSearchHistoryItems();
    print('=== 검색 기록 ===');
    for (var item in items) {
      print('${item.term}: ${item.frequency}회, 마지막 검색: ${item.lastSearched}');
    }
  }
}
