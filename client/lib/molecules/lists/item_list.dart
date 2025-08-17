import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/core/constants/image_paths.dart';
import 'package:client/models/item_model.dart';
import 'package:client/molecules/cards/item_card.dart';
import 'package:flutter/material.dart';

class ItemList extends StatelessWidget {
  final List<ItemModel> items;
  final Function(int)? onItemTap;
  final EdgeInsetsGeometry? padding;

  const ItemList({
    super.key,
    required this.items,
    this.onItemTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    // 아이템과 섹션을 포함한 전체 리스트 생성
    List<Widget> allItems = [];

    for (int i = 0; i < items.length; i++) {
      // 아이템 추가
      allItems.add(
        ItemCard(
          name: items[i].title.length > 10
              ? '${items[i].title.substring(0, 10)}...'
              : items[i].title,
          location: items[i].foundLocation,
          updatedAt: items[i].registeredDate,
          status: items[i].status ?? '',
          imageUrl: items[i].imageUrl,
          onDetailPressed: onItemTap != null
              ? () => onItemTap!(items[i].id)
              : null,
          padding: padding,
        ),
      );

      // 10번째마다 (인덱스가 9, 19, 29... 일 때) 섹션 추가
      if ((i + 1) % 10 == 0 && i < items.length - 1) {
        allItems.add(_buildReportSection());
      }
    }

    // 아이템이 10개 미만이거나 10의 배수가 아닌 경우 마지막에 섹션 추가
    if (items.isNotEmpty && items.length < 10 ||
        items.length % 10 != 0 ||
        items.isEmpty) {
      allItems.add(_buildReportSection());
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: allItems.length,
      separatorBuilder: (context, index) => SizedBox(height: 10),
      itemBuilder: (context, index) => allItems[index],
    );
  }

  Widget _buildReportSection() {
    return SizedBox(
      child: Column(
        children: [
          if (items.isEmpty) Image.asset(ImagePaths.depressingYogi, width: 150),
          SizedBox(height: 10),
          Text("잃어버린 물건이 보이지 않나요?", style: AppTextStyle.bold_14()),
          SizedBox(height: 6),
          MainButton(
            borderRadius: 20,
            backgroundColor: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
          SizedBox(height: 10),
        ],
      ),
    );
  }
}
