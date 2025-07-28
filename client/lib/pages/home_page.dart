import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/organisms/home/home_item_card_list.dart';
import 'package:client/organisms/home_content.dart';
import 'package:client/organisms/home_header.dart';
import 'package:client/templates/home_page_template.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static final List<HomeItemCardModel> cardData = [
    HomeItemCardModel(
      imageUrl: "assets/images/iphone_image.png",
      date: "2025-02-25",
      category: "iphone",
    ),
    HomeItemCardModel(
      imageUrl: "https://picsum.photos/200/300",
      date: "2025-01-01",
      category: "카테고리",
    ),
    HomeItemCardModel(
      imageUrl: "https://picsum.photos/200/300",
      date: "2025-01-01",
      category: "카테고리",
    ),
  ];

  static final List<String> categories = [
    "스마트폰",
    "지갑",
    "이어폰",
    "시계",
    "악세서리",
    "기타",
  ];

  @override
  Widget build(BuildContext context) {
    return HomePageTemplate(
      homeHeader: HomeHeader(
        logoImagePath: "assets/images/yogi.png",
        logoText: "여기 있잖아",
        heroText: '요기와 함께\n잃어버린 물건을 찾으세요!',
        onSearchTap: () {
          FocusScope.of(context).unfocus();
          Navigator.pushNamed(context, "/search");
        },
      ),
      homeContent: HomeContent(
        categories: categories,
        itemCardList: HomeItemCardList(cardData: cardData),
        locationText: "강남구 역삼동 주변 최신 분실물",
        onCategoryTap: (category) {
          // 카테고리 선택 액션
          print('카테고리 선택: $category');
        },
        onReportPressed: () {
          // 신고 버튼 액션
          print('신고 버튼 클릭');
        },
      ),
      backgroundImage: Positioned(
        bottom: 60,
        left: 58,
        child: Image.asset("assets/images/dot_yogi.png", width: 68),
      ),
    );
  }
}
