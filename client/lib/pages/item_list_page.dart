import 'package:client/atoms/boxes/border_box.dart';
import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:flutter/material.dart';

class ItemListPage extends StatelessWidget {
  const ItemListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        child: Container(
          padding: EdgeInsets.only(top: 24, left: 20, right: 20, bottom: 70),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.arrow_back_ios, size: 24),
                  MainInput(leadingIcon: Icon(Icons.search, size: 24)),
                  BorderBox(child: Icon(Icons.filter_list, size: 24)),
                ],
              ), // Search Bar
              Container(
                width: double.infinity,
                decoration: BoxDecoration(),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text("삼성 제트플립"),
                        Text("경기도 부천시 성주로 에이아파트"),
                        Text("2025.03.20"),
                        Row(
                          children: [
                            MainButton(child: Text("자세히 보기")),
                            Text("보관중"),
                          ],
                        ),
                      ],
                    ),
                    Image.asset("assets/images/iphone_image.png", width: 120),
                  ],
                ),
              ), // Item Card
              Container(
                decoration: BoxDecoration(),
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Text("잃어버린 물건이 보이지 않나요?"),
                    MainButton(
                      child: Row(
                        children: [
                          Icon(Icons.alarm, size: 24),
                          Text("내가 잃어버린 물건 신고하러가기"),
                          Icon(Icons.arrow_forward_ios, size: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
