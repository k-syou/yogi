import 'package:client/core/constants/category_icons.dart';
import 'package:client/core/services/api/api_items.dart';
import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/models/item_model.dart';
import 'package:client/templates/home/home_page_template.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 데이터 상태
  late List<HomeItemCardModel> cardData;
  late List<Map<String, dynamic>> categories;
  late List<ItemModel> items;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  // 데이터 초기화
  void _initializeData() async {
    items = await ApiItems().getItemListLatest();
    cardData = items
        .map(
          (item) => HomeItemCardModel(
            imageUrl: item.imageUrl,
            date: item.registeredDate,
            category: item.title,
          ),
        )
        .toList();

    categories = CategoryIcons().categoryIcons.map((category) {
      return {
        'icon': category.icon,
        'text': category.koName,
        'category': category,
      };
    }).toList();
  }

  // 이벤트 핸들러들
  void _onSearchTap() {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, "/search");
  }

  void _onCategoryTap(int index) {
    // 카테고리 선택 액션
    print('카테고리 선택: $index');
    // TODO: 카테고리별 필터링 로직 구현
  }

  void _onReportPressed() {
    // 신고 버튼 액션
    print('신고 버튼 클릭');
    // TODO: 신고 페이지로 이동 로직 구현
  }

  // 데이터 새로고침 (필요시)
  void _refreshData() {
    setState(() {
      _initializeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return HomePageTemplate(
      // Header 데이터
      logoImagePath: "assets/images/yogi.png",
      logoText: "여기 있잖아",
      heroText: '요기와 함께\n잃어버린 물건을 찾으세요!',
      onSearchTap: _onSearchTap,

      // Content 데이터
      categories: categories,
      cardData: cardData,
      locationText: "강남구 역삼동 주변 최신 분실물",
      selectedCategoryIndex: -1,
      onCategoryTap: _onCategoryTap,
      onReportPressed: _onReportPressed,

      // Background 데이터 - ReportButton 뒤쪽에 위치하도록 오프셋 설정
      backgroundImagePath: "assets/images/loading_yogi.png",
      backgroundImageOffset: const Offset(20, -50), // ReportButton 뒤쪽에 겹치도록 조정
    );
  }
}
