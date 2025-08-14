import 'package:flutter/material.dart';

class HomeItemCardModel {
  final String imageUrl;
  late final ImageProvider imageProvider;
  final String date;
  final String category;
  final int id;

  HomeItemCardModel({
    required this.imageUrl,
    required this.date,
    required this.category,
    required this.id,
  }) {
    // print("home_item_card_model imageUrl: $imageUrl");
    if (imageUrl.contains("http")) {
      imageProvider = NetworkImage(imageUrl);
    } else {
      imageProvider = AssetImage(imageUrl);
    }
  }
}
