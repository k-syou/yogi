import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                MainButton(child: Icon(Icons.arrow_back_ios)),
                MainInput(
                  leadingIcon: Icon(Icons.search, size: 24),
                  hintText: "무엇을 잃어버리셨나요?",
                ),
              ],
            ),
            Text("최근 검색어"),
            Container(
              height: 20,
              decoration: BoxDecoration(color: Colors.black),
              child: Text("검색어 리스트..."),
            ), // TODO: 최근 검색어 리스트 구현 필요
            Text("추천 검색어"),
            Container(
              height: 20,
              decoration: BoxDecoration(color: Colors.black),
              child: Text("검색어 리스트..."),
            ), // TODO: 추천 검색어 리스트 구현 필요
            Stack(
              children: [
                Positioned(
                  child: Text("잃어버린 물건이 있나요???"), // TODO: 말풍선 구현 필요
                ),
                Positioned(child: Image.asset("assets/images/yogi.png")),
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
          ],
        ),
      ),
    ); // TODO: 전반적인 스타일 구현 필요
  }
}
