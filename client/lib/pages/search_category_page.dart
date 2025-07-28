import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

class SearchCategoryPage extends StatelessWidget {
  const SearchCategoryPage({super.key});

  void goBack(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray_2,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: SafeArea(
          bottom: false,
          child: Container(
            padding: EdgeInsets.only(top: 20, left: 20, right: 20),
            child: Row(
              children: [
                MainButton(
                  onPressed: () => goBack(context),
                  width: 48,
                  height: 48,
                  backgroundColor: AppColors.white,
                  borderRadius: 10,
                  child: Icon(Icons.arrow_back_ios_new, size: 16),
                ),
                Expanded(
                  child: Center(
                    child: Text("카테고리", style: AppTextStyle.bold_14()),
                  ),
                ),
                SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text("물품 종류", style: AppTextStyle.bold_14()),
                  ),
                  SizedBox(height: 8),
                  Container(
                    height: 20,
                    decoration: BoxDecoration(color: Colors.black),
                    child: Text("물품 종류 리스트 뷰 구현..."),
                  ), // TODO: 물품 종류 리스트 뷰 구현 필요
                ],
              ),
            ),

            SizedBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text("색상", style: AppTextStyle.bold_14()),
                  ),
                  Container(
                    height: 20,
                    decoration: BoxDecoration(color: Colors.black),
                    child: Text("색상 리스트..."),
                  ),
                ],
              ),
            ), // TODO: 색상 리스트 뷰 구현 필요

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  SizedBox(
                    child: Row(
                      children: [
                        Icon(Icons.refresh),
                        Text("25개", style: AppTextStyle.bold_16()),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: MainButton(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary_1,
                      child: Text("분실물 보기", style: AppTextStyle.bold_16()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
