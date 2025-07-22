import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/templates/home_templates.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeTemplates(
      cardData: [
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
      ],
      snackBarContent: "분실한 물건을 찾은거 같아요!!",
      mainContent: "싸피님, 안녕하세요!\n물건을 잃어버리셨나요?",
      registerItemButtonTitle: "분실물 등록하기",
      registerItemButtonSubTitle: "consectetur.",
    );
  }
}
