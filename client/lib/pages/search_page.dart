import 'package:client/atoms/boxes/speech_bubble.dart';
import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/atoms/tags/main_tag.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/services/autocomplete_service.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<String> recentSearchList = ["삼성", "애플", "S22 이하", "S23 이상", "시계"];
  List<String> recommendedSearchList = [
    "삼성",
    "애플",
    "S22 이하",
    "S23 이상",
    "Z폴드",
    "Z플립",
    "갤럭시",
  ];
  late TextEditingController _searchController;
  bool _isSearchEmpty = true;
  List<String> _autoCompleteList = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
    _initializeAutocompleteService();
  }

  Future<void> _initializeAutocompleteService() async {
    try {
      await AutocompleteService.instance.initialize();
      print('자동완성 서비스 초기화 완료');
    } catch (e) {
      print('자동완성 서비스 초기화 실패: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _isSearchEmpty = _searchController.text.isEmpty;
      // print("search: ${_searchController.text}");

      if (_searchController.text.isEmpty) {
        _autoCompleteList = [];
      } else {
        _autoCompleteList = AutocompleteService.instance.search(
          _searchController.text,
        );
      }
    });
  }

  void goBack() {
    // 포커스 해제
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const double horizontalPadding = 20;
    return Scaffold(
      backgroundColor: Color(0xffF2F4F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            // 검색 바
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  MainButton(
                    onPressed: goBack,
                    width: 48,
                    height: 48,
                    backgroundColor: AppColors.white,
                    borderRadius: 10,
                    child: Icon(Icons.arrow_back_ios_new, size: 16),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: MainInput(
                      controller: _searchController,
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
                      onSubmitted: (value) {
                        Navigator.pushNamed(context, "/item-list");
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 26),
            if (_isSearchEmpty) ...[
              // 최근 검색어
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Text(
                  "최근 검색어",
                  style: AppTextStyle.regular_10(color: Colors.black),
                ),
              ),
              SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: recentSearchList.asMap().entries.map((entry) {
                    int index = entry.key;
                    String text = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? horizontalPadding : 0,
                        right: index < recentSearchList.length - 1
                            ? 10
                            : horizontalPadding,
                      ),
                      child: MainTag(
                        text: text,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        borderRadius: 10,
                        border: Border.all(color: AppColors.black, width: 1),
                        textStyle: AppTextStyle.regular_12(
                          color: AppColors.black,
                        ),
                        isDeleteable: true,
                        selectedBackgroundColor: AppColors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 20),

              // 추천 검색어
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Text(
                  "추천 검색어",
                  style: AppTextStyle.regular_10(color: Colors.black),
                ),
              ),
              SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: recommendedSearchList.asMap().entries.map((entry) {
                    int index = entry.key;
                    String text = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? horizontalPadding : 0,
                        right: index < recommendedSearchList.length - 1
                            ? 10
                            : horizontalPadding,
                      ),
                      child: MainTag(
                        text: text,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        borderRadius: 10,
                        border: Border.all(color: AppColors.black, width: 1),
                        textStyle: AppTextStyle.regular_12(
                          color: AppColors.black,
                        ),
                        selectedBackgroundColor: AppColors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 45),

              // 물건 신고
              Center(
                child: SpeechBubble(
                  backgroundColor: Color(0xffebebeb),
                  // backgroundColor: Colors.red,
                  child: Text("잃어버린 물건이 있나요???", style: AppTextStyle.bold_12()),
                ),
              ),
              SizedBox(height: 48),

              // 내가 잃어버린 물건 신고하러가기
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -50,
                      left: 30,
                      width: 55,
                      child: Transform.scale(
                        scaleX: -1, // 좌우반전
                        child: Image.asset("assets/images/yogi.png"),
                      ),
                    ),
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
            if (!_isSearchEmpty) ...[
              // 자동완성 검색어
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.search, size: 18),
                            SizedBox(width: 10),
                            Text(
                              _autoCompleteList[index],
                              style: AppTextStyle.regular_14(),
                            ),
                          ],
                        ),
                        Icon(Icons.keyboard_arrow_right_rounded, size: 18),
                      ],
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Container(
                      height: 1,
                      width: double.infinity,
                      color: Color(0xffE5E5E5),
                    ),
                  );
                },
                itemCount: _autoCompleteList.length,
              ),
              if (_autoCompleteList.isNotEmpty) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Container(
                    height: 1,
                    width: double.infinity,
                    color: Color(0xffE5E5E5),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
