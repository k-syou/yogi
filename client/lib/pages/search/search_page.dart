import 'package:client/atoms/boxes/speech_bubble.dart';
import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/providers/search_provider.dart';
import 'package:client/core/services/api/api_constants.dart';
import 'package:client/core/services/autocomplete_service.dart';
import 'package:client/core/services/search_history_service.dart';
import 'package:client/molecules/lists/autocomplete_list.dart';
import 'package:client/organisms/headers/search_header.dart';
import 'package:client/molecules/sections/search_section.dart';
import 'package:client/templates/search/search_page_template.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<String> recentSearchList = [];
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
    _initializeRecommendKeywords();
    _loadSearchHistory(); // 검색 기록 로드
  }

  // 검색 기록 로드
  Future<void> _loadSearchHistory() async {
    try {
      final history = await SearchHistoryService.getSearchHistory();
      setState(() {
        recentSearchList = history;
      });
    } catch (e) {
      print('검색 기록 로드 실패: $e');
    }
  }

  // 검색어 추가
  Future<void> _addToSearchHistory(String term) async {
    try {
      await SearchHistoryService.addSearchTerm(term);
      await _loadSearchHistory(); // 목록 새로고침
    } catch (e) {
      print('검색어 추가 실패: $e');
    }
  }

  // 검색어 삭제
  Future<void> _removeFromSearchHistory(String term) async {
    try {
      await SearchHistoryService.removeSearchTerm(term);
      await _loadSearchHistory(); // 목록 새로고침
    } catch (e) {
      print('검색어 삭제 실패: $e');
    }
  }

  Future<void> _initializeAutocompleteService() async {
    try {
      await AutocompleteService.instance.initialize();
      print('자동완성 서비스 초기화 완료');
    } catch (e) {
      print('자동완성 서비스 초기화 실패: $e');
    }
  }

  Future<void> _initializeRecommendKeywords() async {
    try {
      final keywords = await ApiConstants().getRecommendKeywords();
      setState(() {
        recommendedSearchList = keywords.map((e) => e.searchKeyword).toList();
      });
    } catch (e) {
      print('추천 검색어 초기화 실패: $e');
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
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
  }

  // 검색 실행 시 호출되는 함수
  void _onSearchSubmitted(String value) {
    if (value.isNotEmpty) {
      _addToSearchHistory(value);
      // SearchProvider에 즉시 설정
      context.read<SearchProvider>().setSearchQuery(value);
      print('🔍 검색어 설정: "$value"');
    } else {
      context.read<SearchProvider>().clearSearchQuery();
      print('🔍 검색어 초기화');
    }
    Navigator.pushNamed(context, "/item-list");
  }

  void _onFilterPressed() {
    Navigator.pushNamed(context, "/search-category");
  }

  @override
  Widget build(BuildContext context) {
    return SearchPageTemplate(
      searchHeader: SearchHeader(
        controller: _searchController,
        onBackPressed: goBack,
        onSubmitted: _onSearchSubmitted, // 수정된 함수 사용
        onFilterPressed: _onFilterPressed,
      ),
      // searchHeader: SizedBox(height: 40),
      searchSections: _isSearchEmpty
          ? [
              if (recentSearchList.isNotEmpty) ...[
                SearchSection(
                  title: "최근 검색어",
                  tags: recentSearchList,
                  isDeleteable: true,
                  isSelectable: true,
                  onDelete: (term) =>
                      _removeFromSearchHistory(term), // 삭제 콜백 추가
                  onTap: (term) {
                    _searchController.text = term;
                    _onSearchSubmitted(term);
                  },
                ),
              ],
              SearchSection(
                title: "추천 검색어",
                tags: recommendedSearchList,
                isSelectable: true,
                onTap: (term) {
                  _searchController.text = term;
                  _onSearchSubmitted(term);
                },
              ),
            ]
          : [],
      speechBubble: _isSearchEmpty
          ? SpeechBubble(
              backgroundColor: Color(0xffebebeb),
              child: Text("잃어버린 물건이 있나요???", style: AppTextStyle.bold_12()),
            )
          : null,
      reportButton: _isSearchEmpty
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -50,
                  left: 30,
                  width: 55,
                  child: Transform.scale(
                    scaleX: -1,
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
                            Icon(Icons.keyboard_arrow_right_outlined, size: 24),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : null,
      autocompleteList: !_isSearchEmpty
          ? Container(
              padding: EdgeInsets.only(bottom: 100),
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(context).size.height * 0.5, // 화면 높이의 50%로 제한
              ),
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: AutocompleteList(
                  items: _autoCompleteList,
                  onItemTap: (text) {
                    _searchController.text = text;
                    _onSearchSubmitted(text); // 수정된 함수 사용
                  },
                ),
              ),
            )
          : null,
    );
  }
}
