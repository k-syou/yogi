import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/providers/search_provider.dart';
import 'package:client/core/services/api/api_items.dart';
import 'package:client/models/item_model.dart';
import 'package:client/molecules/lists/item_list.dart';
import 'package:client/organisms/headers/search_header.dart';
import 'package:client/templates/search/item_list_page_template.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ItemListPage extends StatefulWidget {
  const ItemListPage({super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  void goHome(BuildContext context) {
    Navigator.pushNamed(context, "/");
  }

  List<ItemModel> itemList = [];

  @override
  void initState() {
    super.initState();
    getItemList();
  }

  Future<void> getItemList() async {
    final searchProvider = Provider.of<SearchProvider>(context);
    final searchParams = searchProvider.getSearchParameters();
    itemList = await ApiItems().getItemSearch(searchParams);
  }

  @override
  Widget build(BuildContext context) {
    return ItemListPageTemplate(
      searchHeader: SearchHeader(
        isEnabled: false,
        onBackPressed: () => goHome(context),
        onTap: () {
          Navigator.pushNamed(context, "/search");
        },
        onFilterPressed: () => Navigator.pushNamed(context, "/search-category"),
      ),
      itemList: ItemList(
        items: itemList,
        onItemTap: (id) {
          // 아이템 상세 페이지로 이동
          print('아이템 상세 페이지로 이동: $id');
          Navigator.pushNamed(context, "/item-detail", arguments: id);
        },
      ),
      bottomSection: Container(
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
                        Icon(Icons.keyboard_arrow_right_outlined, size: 24),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
