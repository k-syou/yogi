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
  bool _isDataInitialized = false;

  List<Map<String, dynamic>> colors = [];

  // 메인 카테고리 아이콘 매핑
  final Map<String, Widget> categoryIcons = {};

  @override
  void initState() {
    super.initState();
    // Provider 접근하지 않음 - didChangeDependencies에서 처리
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDataInitialized) {
      _initializeData();
      _isDataInitialized = true;
    }

    // CategoryProvider의 상태 변화 감지
    final categoryProvider = context.watch<CategoryProvider>();
    if (categoryProvider.categories.isNotEmpty && categories.isEmpty) {
      setState(() {
        categories = categoryProvider.categories;
      });
    }
  }

  // 초기화 로직을 별도 메서드로 분리
  Future<void> _initializeData() async {
    // CategoryProvider에서 카테고리 데이터 가져오기
    final categoryProvider = context.read<CategoryProvider>();

    // 카테고리 데이터가 로드되지 않았다면 로드
    if (categoryProvider.categories.isEmpty && !categoryProvider.isLoading) {
      await categoryProvider.loadCategories();
    }

    // 데이터가 로드되면 상태 업데이트
    if (mounted) {
      setState(() {
        categories = categoryProvider.categories;
      });
    }

    // 카테고리 아이콘 초기화
    for (var category in CategoryIcons().categoryIcons) {
      categoryIcons[category.koName ?? category.enName] = category.icon;
    }

    // 색상 데이터 초기화
    try {
      final colorsData = await ApiConstants().getColors();
      if (mounted) {
        setState(() {
          colors = colorsData.map((color) {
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

    // SearchProvider에 카테고리 ID 설정
    final searchProvider = context.read<SearchProvider>();
    searchProvider.setSelectedCategory(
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

    // 선택된 색상들을 SearchProvider에 설정
    searchProvider.clearSelectedColors(); // 기존 색상 초기화
    for (int colorIndex in selectedColorIndexes) {
      // 색상 ID를 가져오는 로직 (실제 색상 ID가 있다면 여기서 설정)
      // 현재는 색상 인덱스를 ID로 사용 (임시)
      searchProvider.addColor(colorIndex);
    }

    print('선택된 카테고리: $selectedCategory');
    print('선택된 서브 카테고리: $selectedSubCategory');
    print('선택된 서브 서브 카테고리: $selectedSubSubCategory');
    print(
      '선택된 색상: ${selectedColorIndexes.isNotEmpty ? selectedColorIndexes.map((i) => colors[i]['text']).join(', ') : '없음'}',
    );

    // 아이템 리스트 페이지로 이동
    Navigator.pushNamed(context, "/item-list");
  }

  @override
  Widget build(BuildContext context) {
    // CategoryProvider의 로딩 상태 확인
    final categoryProvider = context.watch<CategoryProvider>();

    // 카테고리 데이터가 로드되지 않았거나 로딩 중인 경우
    if (categoryProvider.isLoading || categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text("카테고리"),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => goBack(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("카테고리를 불러오는 중..."),
            ],
          ),
        ),
      );
    }

    // 메인 카테고리 데이터 변환
    final List<Map<String, dynamic>> mainCategories = categories.map((
      category,
    ) {
      return {
        'icon': categoryIcons[category.title] ?? categoryIcons['기타'],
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
