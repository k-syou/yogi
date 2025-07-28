import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/utils/color_utils.dart';
import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/organisms/home/home_item_card_list.dart';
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
    return Scaffold(
      backgroundColor: AppColors.gray_2,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(185),
        child: Container(
          height: 185,
          color: AppColors.primary_1, // 상단까지 색상 적용
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SafeArea(
            bottom: false, // 하단 패딩은 필요 없으니 false
            child: Center(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.end,
                      // crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 43,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    "assets/images/yogi.png",
                                    width: 19,
                                  ),

                                  SizedBox(width: 8),
                                  Text(
                                    "여기 있잖아",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: withOpacityValue(
                                        AppColors.black,
                                        0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Icon(Icons.menu, size: 24),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  '요기와 함께\n잃어버린 물건을 찾으세요!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, 24),
                    child: MainInput(
                      isEnabled: false,
                      onTap: () {
                        // 현재 포커스 해제
                        FocusScope.of(context).unfocus();
                        Navigator.pushNamed(context, "/search");
                      },
                      boxShadow: [
                        BoxShadow(
                          color: withOpacityValue(AppColors.black, 0.08),
                          blurRadius: 4,
                          offset: Offset(0, 4),
                        ),
                      ],
                      hintText: '무엇을 잃어버리셨나요?',
                      fillColor: AppColors.white,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(style: BorderStyle.none),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(style: BorderStyle.none),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(style: BorderStyle.none),
                      ),
                      leadingIcon: Icon(Icons.search, size: 18),
                      textStyle: AppTextStyle.regular_14(),
                      hintStyle: AppTextStyle.regular_14(color: Colors.grey),
                    ),
                  ), // 검색 바
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: 60,
            left: 58,
            child: Image.asset("assets/images/dot_yogi.png", width: 68),
          ),
          // ListView를 Stack의 자식으로 빼서 overflow 허용
          Positioned(
            left: 0,
            right: 0,
            top: 50 + 24, // SizedBox + AppBar 등 고려해서 위치 조정
            child: SizedBox(
              height: 83,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (context, index) => SizedBox(width: 14),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 60,
                    height: 83,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.home, size: 36),
                        SizedBox(height: 8),
                        Text(
                          categories[index],
                          style: AppTextStyle.bold_14(),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 50),
                Text("카테고리 바로가기", style: AppTextStyle.bold_12()),
                SizedBox(height: 83), // ListView가 들어갈 자리만큼 공간 확보
                SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on, size: 24),
                    Text("강남구 역삼동 주변 최신 분실물", style: AppTextStyle.bold_12()),
                  ],
                ),
                SizedBox(height: 6),
                HomeItemCardList(cardData: cardData),
                SizedBox(height: 65),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: MainButton(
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// import 'package:client/models/home/home_item_card_model.dart';
// import 'package:client/templates/home_templates.dart';
// import 'package:flutter/material.dart';

// class HomePage extends StatelessWidget {
//   const HomePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return HomeTemplates(
//       cardData: [
//         HomeItemCardModel(
//           imageUrl: "assets/images/iphone_image.png",
//           date: "2025-02-25",
//           category: "iphone",
//         ),
//         HomeItemCardModel(
//           imageUrl: "https://picsum.photos/200/300",
//           date: "2025-01-01",
//           category: "카테고리",
//         ),
//         HomeItemCardModel(
//           imageUrl: "https://picsum.photos/200/300",
//           date: "2025-01-01",
//           category: "카테고리",
//         ),
//       ],
//       snackBarContent: "분실한 물건을 찾은거 같아요!!",
//       mainContent: "싸피님, 안녕하세요!\n물건을 잃어버리셨나요?",
//       registerItemButtonTitle: "분실물 등록하기",
//       registerItemButtonSubTitle: "consectetur.",
//     );
//   }
// }