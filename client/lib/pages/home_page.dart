import 'package:client/core/constants/category_icons.dart';
import 'package:client/core/constants/image_paths.dart';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/providers/search_provider.dart';
import 'package:client/core/services/api/api_items.dart';
import 'package:client/models/category_model.dart';
import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/models/item_model.dart';
import 'package:client/templates/home/home_page_template.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 데이터 상태
  List<HomeItemCardModel> cardData = [];
  List<Map<String, dynamic>> categories = [];
  late List<ItemModel> items;
  bool _isDataInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDataInitialized) {
      _initializeCategories();
      _isDataInitialized = true;
    }

    // CategoryProvider의 상태 변화 감지
    final categoryProvider = context.watch<CategoryProvider>();
    if (categoryProvider.categories.isNotEmpty && categories.isEmpty) {
      _initializeCategories();
    }

    // 홈페이지 진입 시 SearchProvider 초기화 보장 (빌드 완료 후 실행)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final searchProvider = context.read<SearchProvider>();
        if (searchProvider.hasSearchConditions) {
          print('🔍 홈페이지 진입 - SearchProvider 초기화');
          searchProvider.clearAllSearchConditions();
        }
      }
    });
  }

  // 카테고리 데이터 초기화
  void _initializeCategories() {
    final categoryProvider = context.read<CategoryProvider>();

    // 카테고리 아이콘 매핑 생성
    final Map<String, Widget> categoryIcons = {};
    for (var category in CategoryIcons().categoryIcons) {
      categoryIcons[category.koName ?? category.enName] = category.icon;
    }

    // CategoryProvider에서 카테고리 데이터 가져오기
    final List<CategoryModel> categoryData = categoryProvider.categories;

    setState(() {
      categories = categoryData.map((category) {
        return {
          'icon': categoryIcons[category.title] ?? categoryIcons['기타'],
          'text': category.title,
          'category': category,
        };
      }).toList();
    });
  }

  // 데이터 초기화
  void _initializeData() async {
    items = await ApiItems().getItemListLatest();

    setState(() {
      cardData = items
          .map(
            (item) => HomeItemCardModel(
              imageUrl: item.imageUrl,
              date: item.registeredDate,
              category: item.title.length > 10
                  ? '${item.title.substring(0, 10)}...'
                  : item.title,
              id: item.id,
            ),
          )
          .toList();
      // print("cardData: $cardData");
    });
  }

  // 이벤트 핸들러들
  void _onSearchTap() {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, "/search");
  }

  void _onCategoryTap(int index) {
    // 카테고리 선택 액션
    // categoryData 의 index 번째의 id 값을
    // searchProvider에 설정 후
    // itemListPage로 이동
    final searchProvider = context.read<SearchProvider>();

    // categories[index]['category']에서 CategoryModel을 가져와서 id 사용
    final CategoryModel selectedCategory = categories[index]['category'];
    searchProvider.setSelectedCategory(selectedCategory.id);

    print('🔍 홈페이지 카테고리 선택:');
    print('  - 선택된 카테고리: ${selectedCategory.title}');
    print('  - 카테고리 ID: ${selectedCategory.id}');

    Navigator.pushNamed(context, "/item-list");
  }

  void _onReportPressed() {
    // 신고 버튼 액션
    print('신고 버튼 클릭');
    Navigator.pushNamed(context, "/item-report");
  }

  // 데이터 새로고침 (필요시)
  void _refreshData() {
    setState(() {
      _initializeData();
    });
  }

  void _onMenuPressed() {
    Navigator.pushNamed(context, "/my-page");
  }

  void _onCardButtomPressed(int id) {
    print('🔍 홈페이지 카드 버튼 클릭: $id');
    Navigator.pushNamed(context, "/item-detail", arguments: {"itemId": id});
  }

  @override
  Widget build(BuildContext context) {
    // CategoryProvider의 로딩 상태 확인
    final categoryProvider = context.watch<CategoryProvider>();

    // 카테고리 데이터가 로드되지 않았거나 로딩 중인 경우
    if (categoryProvider.isLoading || categories.isEmpty) {
      return Scaffold(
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

    return HomePageTemplate(
      // Header 데이터
      logoImagePath: ImagePaths.logoYogi,
      logoText: "여기 있잖아",
      heroText: '요기와 함께\n잃어버린 물건을 찾으세요!',
      onSearchTap: _onSearchTap,
      onMenuPressed: _onMenuPressed,

      // Content 데이터
      categories: categories,
      cardData: cardData,
      locationText: "강남구 역삼동 주변 최신 분실물",
      selectedCategoryIndex: -1,
      onCategoryTap: _onCategoryTap,
      onReportPressed: _onReportPressed,
      onCardButtomPressed: _onCardButtomPressed,

      // Background 데이터 - ReportButton 뒤쪽에 위치하도록 오프셋 설정
      backgroundImagePath: ImagePaths.loadingYogi,
      backgroundImageOffset: const Offset(20, -50), // ReportButton 뒤쪽에 겹치도록 조정
    );
  }
}
