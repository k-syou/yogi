import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/constants/image_paths.dart';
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
  bool _isDataLoaded = false;

  @override
  void initState() {
    super.initState();
    // Provider 접근하지 않음
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDataLoaded) {
      getItemList();
      _isDataLoaded = true;
    }
  }

  Future<void> getItemList() async {
    final searchProvider = context.read<SearchProvider>();
    final searchParams = searchProvider.getSearchParameters();
    print('🔍 getItemList - SearchProvider 상태:');
    print('  - searchQuery: "${searchProvider.searchQuery}"');
    print('  - selectedCategoryId: ${searchProvider.selectedCategoryId}');
    print('  - selectedColorIds: ${searchProvider.selectedColorIds}');
    print('  - searchParams: $searchParams');

    final items = await ApiItems().getItemSearch(searchParams);
    setState(() {
      itemList = items;
    });
  }

  void _onFilterPressed(BuildContext context) {
    Navigator.pushNamed(context, "/search-category");
  }

  void _onBackPressed(BuildContext context) {
    Navigator.pop(context);
  }

  void _onInputPressed(BuildContext context) {
    Navigator.pushNamed(context, "/search");
  }

  void _onItemTap(BuildContext context, int id) {
    Navigator.pushNamed(context, "/item-detail", arguments: {'itemId': id});
  }

  @override
  Widget build(BuildContext context) {
    // SearchProvider에서 searchQuery 값을 가져옴
    final searchProvider = context.watch<SearchProvider>();
    final searchQuery = searchProvider.searchQuery;

    // print('🔍 ItemListPage - SearchProvider 상태:');
    // print('  - searchQuery: "$searchQuery"');
    // print('  - selectedCategoryId: ${searchProvider.selectedCategoryId}');
    // print('  - selectedColorIds: ${searchProvider.selectedColorIds}');
    // print('  - hasSearchConditions: ${searchProvider.hasSearchConditions}');

    return ItemListPageTemplate(
      searchHeader: SearchHeader(
        isEnabled: false,
        searchText: searchQuery.isNotEmpty
            ? searchQuery
            : null, // searchQuery가 있으면 전달
        onBackPressed: () => _onBackPressed(context),
        onTap: () => _onInputPressed(context),
        onFilterPressed: () => _onFilterPressed(context),
      ),
      itemList: ItemList(
        items: itemList,
        onItemTap: (id) => _onItemTap(context, id),
      ),
      // bottomSection 제거 - 이제 ItemList 내부에서 10번째마다 표시됨
    );
  }
}
