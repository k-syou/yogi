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
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        return ItemCard(
          name: item.title,
          location: item.foundLocation,
          updatedAt: item.registeredDate,
          status: item.status ?? '',
          imageUrl: item.imageUrl,
          onDetailPressed: onItemTap != null ? () => onItemTap!(item.id) : null,
          padding: padding,
        );
      },
    );
  }
}
