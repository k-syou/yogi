import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ItemListPageTemplate extends StatelessWidget {
  final Widget searchHeader;
  final Widget itemList;
  final Widget? bottomSection;
  final EdgeInsetsGeometry? padding;

  const ItemListPageTemplate({
    super.key,
    required this.searchHeader,
    required this.itemList,
    this.bottomSection,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray_2,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: SafeArea(
          bottom: false,
          child: Container(color: Color(0xffF2F4F5), child: searchHeader),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: padding ?? EdgeInsets.symmetric(horizontal: 20),
                child: itemList,
              ),
              if (bottomSection != null) ...[bottomSection!],
            ],
          ),
        ),
      ),
    );
  }
}
