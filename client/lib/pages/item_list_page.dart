import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/models/Item/item_model.dart';
import 'package:flutter/material.dart';

class ItemListPage extends StatelessWidget {
  const ItemListPage({super.key});

  void goBack(BuildContext context) {
    Navigator.pushNamed(context, "/");
  }

  static List<ItemModel> itemList = [
    ItemModel(
      id: "1",
      name: "삼성 제트플립",
      description: "경기도 부천시 성주로 에이아파트",
      imageUrl: "assets/images/iphone_image.png",
      location: "경기도 부천시 성주로 에이아파트",
      updatedAt: "2025-03-20",
      status: "보관중",
      category1: "스마트폰",
      category2: "삼성",
      category3: "Z플립",
    ),
    ItemModel(
      id: "2",
      name: "애플 아이폰",
      description: "경기도 부천시 성주로 에이아파트",
      imageUrl: "assets/images/iphone_image.png",
      location: "경기도 부천시 성주로 에이아파트",
      updatedAt: "2025-03-20",
      status: "보관중",
      category1: "스마트폰",
      category2: "애플",
      category3: "아이폰",
    ),
    ItemModel(
      id: "3",
      name: "애플 아이폰",
      description: "경기도 부천시 성주로 에이아파트",
      imageUrl: "assets/images/iphone_image.png",
      location: "경기도 부천시 성주로 에이아파트",
      updatedAt: "2025-03-20",
      status: "보관중",
      category1: "스마트폰",
      category2: "애플",
      category3: "아이폰",
    ),
    ItemModel(
      id: "4",
      name: "애플 아이폰",
      description: "경기도 부천시 성주로 에이아파트",
      imageUrl: "assets/images/iphone_image.png",
      location: "경기도 부천시 성주로 에이아파트",
      updatedAt: "2025-03-20",
      status: "보관중",
      category1: "스마트폰",
      category2: "애플",
      category3: "아이폰",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF2F4F5),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: SafeArea(
          bottom: false,
          child: Container(
            color: Color(0xffF2F4F5),
            padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 16),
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
                SizedBox(width: 12),
                Expanded(
                  child: MainInput(
                    isEnabled: false,
                    onTap: () {
                      Navigator.pushNamed(context, "/search");
                    },
                    leadingIcon: Icon(Icons.search, size: 24),
                    hintText: "무엇을 잃어버리셨나요?",
                    hintStyle: AppTextStyle.regular_14(color: Colors.grey),
                    fillColor: AppColors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(width: 6),
                MainButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, "/search-category"),
                  width: 48,
                  height: 48,
                  backgroundColor: AppColors.white,
                  borderRadius: 10,
                  child: Icon(Icons.filter_list, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: itemList.length,
                    separatorBuilder: (context, index) => SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = itemList[index];
                      return Container(
                        padding: EdgeInsets.all(20),
                        // width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 120, // 이미지 높이와 동일하게 설정
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: AppTextStyle.bold_16(),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          item.location,
                                          style: AppTextStyle.regular_10(
                                            color: AppColors.black,
                                          ),
                                        ),
                                        Text(
                                          item.updatedAt,
                                          style: AppTextStyle.regular_12(
                                            color: AppColors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        MainButton(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 20,
                                          ),
                                          backgroundColor: AppColors.primary_2,

                                          child: Text(
                                            "자세히 보기",
                                            style: AppTextStyle.regular_12(
                                              color: AppColors.black,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          item.status,
                                          style: AppTextStyle.regular_12(
                                            color: AppColors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Image.asset(item.imageUrl, width: 120),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ), // Item Card
              Container(
                decoration: BoxDecoration(),
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                child: Column(
                  children: [
                    Text("잃어버린 물건이 보이지 않나요?", style: AppTextStyle.bold_14()),
                    SizedBox(height: 6),
                    MainButton(
                      borderRadius: 20,
                      backgroundColor: AppColors.white,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          spacing: 10,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(Icons.share_arrival_time, size: 24),
                            Row(
                              children: [
                                Text(
                                  "내가 잃어버린 물건 신고하러가기",
                                  style: AppTextStyle.regular_12(),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_right_outlined,
                                  size: 24,
                                ),
                              ],
                            ),
                          ],
                        ),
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
