import 'package:client/core/constants/category_icons.dart';
import 'package:client/core/constants/color_palette.dart';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/providers/search_provider.dart';
import 'package:client/core/services/api/api_constants.dart';
import 'package:client/models/category_model.dart';
import 'package:client/templates/search/search_category_page_template.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchCategoryPage extends StatefulWidget {
  const SearchCategoryPage({super.key});

  @override
  State<SearchCategoryPage> createState() => _SearchCategoryPageState();
}

class _SearchCategoryPageState extends State<SearchCategoryPage> {
  int selectedCategoryIndex = -1;
  int selectedSubCategoryIndex = -1;
  int selectedSubSubCategoryIndex = -1;
  List<int> selectedColorIndexes = [];

  // 계층 구조 카테고리 데이터
  List<CategoryModel> categories = [];

  List<Map<String, dynamic>> colors = [];

  // 메인 카테고리 아이콘 매핑
  final Map<String, Widget> categoryIcons = {};

  @override
  void initState() {
    super.initState();
    categories = Provider.of<CategoryProvider>(context).categories;
    _initializeData();
  }

  // 초기화 로직을 별도 메서드로 분리
  Future<void> _initializeData() async {
    // 카테고리 아이콘 초기화
    for (var category in CategoryIcons().categoryIcons) {
      categoryIcons[category.koName ?? category.enName] = category.icon;
    }

    // 색상 데이터 초기화
    try {
      final colorsData = await ApiConstants().getColors();
      // for (var color in colorsData) {
      //   print('color: ${color.koName}');
      //   print('color: ${color.colorCode}');
      //   print('color hex: ${color.colorCode.toRadixString(16)}');
      //   print('color object: ${Color(color.colorCode)}');
      // }
      if (mounted) {
        setState(() {
          colors = colorsData.map((color) {
            // print('색상 생성: ${color.koName} -> ${Color(color.colorCode)}');
            return {
              'text': color.koName,
              'icon': Icon(
                Icons.circle,
                color: Color(color.colorCode),
                size: 30,
              ),
            };
          }).toList();
        });
      }
    } catch (e) {
      print('색상 데이터 로드 실패: $e');
      // 에러 시 기본 색상 데이터 사용
      if (mounted) {
        setState(() {
          colors = ColorPalette().colorList
              .map(
                (color) => {
                  'text': color.koName,
                  'icon': Icon(
                    Icons.circle,
                    color: Color(color.colorCode),
                    size: 30,
                  ),
                },
              )
              .toList();
        });
      }
    }
  }

  void goBack(BuildContext context) {
    Navigator.pop(context);
  }

  void onCategoryTap(int index) {
    setState(() {
      if (selectedCategoryIndex == index) {
        selectedCategoryIndex = -1;
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      } else {
        selectedCategoryIndex = index;
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      }
    });
  }

  void onSubCategoryTap(int index) {
    setState(() {
      if (selectedSubCategoryIndex == index) {
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      } else {
        selectedSubCategoryIndex = index;
        selectedSubSubCategoryIndex = -1;
      }
    });
  }

  void onSubSubCategoryTap(int index) {
    setState(() {
      selectedSubSubCategoryIndex = selectedSubSubCategoryIndex == index
          ? -1
          : index;
    });
  }

  void onColorTap(int index) {
    setState(() {
      if (selectedColorIndexes.contains(index)) {
        selectedColorIndexes.remove(index);
      } else {
        selectedColorIndexes.add(index);
      }
    });
  }

  void onButtonPressed() {
    print('분실물 보기 버튼 클릭');

    String selectedCategory = selectedCategoryIndex >= 0
        ? categories[selectedCategoryIndex].title
        : '없음';

    String selectedSubCategory =
        selectedCategoryIndex >= 0 && selectedSubCategoryIndex >= 0
        ? categories[selectedCategoryIndex]
              .children[selectedSubCategoryIndex]
              .title
        : '없음';

    String selectedSubSubCategory =
        selectedCategoryIndex >= 0 &&
            selectedSubCategoryIndex >= 0 &&
            selectedSubSubCategoryIndex >= 0
        ? categories[selectedCategoryIndex]
              .children[selectedSubCategoryIndex]
              .children[selectedSubSubCategoryIndex]
              .title
        : '없음';

    Provider.of<SearchProvider>(context, listen: false).setSelectedCategory(
      selectedSubSubCategoryIndex >= 0
          ? categories[selectedCategoryIndex]
                .children[selectedSubCategoryIndex]
                .children[selectedSubSubCategoryIndex]
                .id
          : selectedSubCategoryIndex >= 0
          ? categories[selectedCategoryIndex]
                .children[selectedSubCategoryIndex]
                .id
          : selectedCategoryIndex >= 0
          ? categories[selectedCategoryIndex].id
          : null,
    );

    print('선택된 카테고리: $selectedCategory');
    print('선택된 서브 카테고리: $selectedSubCategory');
    print('선택된 서브 서브 카테고리: $selectedSubSubCategory');
    print(
      '선택된 색상: ${selectedColorIndexes.isNotEmpty ? selectedColorIndexes.map((i) => colors[i]['text']).join(', ') : '없음'}',
    );
  }

  @override
  Widget build(BuildContext context) {
    // 메인 카테고리 데이터 변환
    final List<Map<String, dynamic>> mainCategories = categories.map((
      category,
    ) {
      return {
        'icon': categoryIcons[category.title],
        'text': category.title,
        'category': category,
      };
    }).toList();

    return SearchCategoryPageTemplate(
      headerTitle: "카테고리",
      onBackPressed: () => goBack(context),
      categories: mainCategories,
      colors: colors,
      selectedCategoryIndex: selectedCategoryIndex,
      selectedSubCategoryIndex: selectedSubCategoryIndex,
      selectedSubSubCategoryIndex: selectedSubSubCategoryIndex,
      selectedColorIndexes: selectedColorIndexes,
      onCategoryTap: onCategoryTap,
      onSubCategoryTap: onSubCategoryTap,
      onSubSubCategoryTap: onSubSubCategoryTap,
      onColorTap: onColorTap,
      itemCount: 25,
      buttonText: "분실물 보기",
      onButtonPressed: onButtonPressed,
    );
  }
}
