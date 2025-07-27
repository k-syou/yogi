import 'package:client/atoms/buttons/main_button.dart';
import 'package:flutter/material.dart';

class SearchCategoryPage extends StatelessWidget {
  const SearchCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                MainButton(child: Icon(Icons.arrow_back_ios)),
                Text("카테고리"),
              ],
            ),
            Text("물품 종류"),
            Container(
              height: 20,
              decoration: BoxDecoration(color: Colors.black),
              child: Text("물품 종류 리스트 뷰 구현..."),
            ), // TODO: 물품 종류 리스트 뷰 구현 필요
            Text("색상"),
            Container(
              height: 20,
              decoration: BoxDecoration(color: Colors.black),
              child: Text("색상 리스트..."),
            ), // TODO: 색상 리스트 구현 필요
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(1),
                  child: Row(children: [Icon(Icons.refresh), Text("25개")]),
                ),
                MainButton(child: Text("분실물 보기")),
              ],
            ), // TODO: 하단 버튼 박스 구현
          ],
        ),
      ),
    );
  }
}
