import 'package:client/models/item_model.dart';
import 'package:flutter/foundation.dart';

class SearchProvider with ChangeNotifier {
  // 검색 관련 상태
  String _searchQuery = '';
  int? _selectedCategoryId;
  final List<int> _selectedColorIds = [];

  // Getters
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  List<int> get selectedColorIds => List.unmodifiable(_selectedColorIds);

  // 검색 조건이 설정되어 있는지 확인
  bool get hasSearchConditions =>
      _searchQuery.isNotEmpty ||
      _selectedCategoryId != null ||
      _selectedColorIds.isNotEmpty;

  // 검색어 설정
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // 검색어 초기화
  void clearSearchQuery() {
    _searchQuery = '';
    notifyListeners();
  }

  // 카테고리 선택
  void setSelectedCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  // 카테고리 선택 해제
  void clearSelectedCategory() {
    _selectedCategoryId = null;
    notifyListeners();
  }

  // 컬러 선택/해제 (토글)
  void toggleColor(int colorId) {
    if (_selectedColorIds.contains(colorId)) {
      _selectedColorIds.remove(colorId);
    } else {
      _selectedColorIds.add(colorId);
    }
    notifyListeners();
  }

  // 특정 컬러 선택
  void addColor(int colorId) {
    if (!_selectedColorIds.contains(colorId)) {
      _selectedColorIds.add(colorId);
      notifyListeners();
    }
  }

  // 특정 컬러 해제
  void removeColor(int colorId) {
    _selectedColorIds.remove(colorId);
    notifyListeners();
  }

  // 모든 컬러 선택 해제
  void clearSelectedColors() {
    _selectedColorIds.clear();
    notifyListeners();
  }

  // 모든 검색 조건 초기화
  void clearAllSearchConditions() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _selectedColorIds.clear();
    notifyListeners();
  }

  // 검색 파라미터를 Map으로 반환 (API 호출용)
  ItemSearchRequest getSearchParameters() {
    return ItemSearchRequest(
      query: _searchQuery,
      categoryId: _selectedCategoryId,
      colorIds: _selectedColorIds,
    );
  }

  // 검색 조건 개수 반환
  int get searchConditionsCount {
    int count = 0;
    if (_searchQuery.isNotEmpty) count++;
    if (_selectedCategoryId != null) count++;
    if (_selectedColorIds.isNotEmpty) count++;
    return count;
  }
}
