import 'package:flutter/foundation.dart';
import 'package:client/core/services/api/api_categories.dart';
import 'package:client/models/category_model.dart';

class CategoryProvider with ChangeNotifier {
  final ApiCategories _apiCategories = ApiCategories();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasData => _categories.isNotEmpty;

  // 앱 시작 시 카테고리 데이터 로드
  Future<void> loadCategories() async {
    if (_categories.isNotEmpty) return; // 이미 로드된 경우 스킵

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _apiCategories.getCategories();
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('카테고리 로드 실패: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 카테고리 새로고침
  Future<void> refreshCategories() async {
    _categories = [];
    await loadCategories();
  }

  // 특정 카테고리 찾기
  CategoryModel? findCategoryById(int id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  // 카테고리 제목으로 찾기
  CategoryModel? findCategoryByTitle(String title) {
    try {
      return _categories.firstWhere((category) => category.title == title);
    } catch (e) {
      return null;
    }
  }
}
