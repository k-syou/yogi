import 'package:client/models/category_model.dart';
import 'package:client/models/color_model.dart';

class ItemModel {
  final int id;
  final String title;
  final String imageUrl;
  final String foundLocation;
  final String registeredDate;
  final String? status;
  final CategoryModel? category;
  final ColorItemModel? color;

  ItemModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      title = json['title'],
      imageUrl = json['imageUrl'],
      foundLocation = json['foundLocation'],
      registeredDate = json['registeredDate'],
      status = json['status'],
      category = json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
      color = json['color'] != null
          ? ColorItemModel.fromJson(json['color'])
          : null;
}

class ItemSearchRequest {
  final String? query;
  final int? categoryId;
  final List<int>? colorIds;

  ItemSearchRequest.fromJson(Map<String, dynamic> json)
    : query = json['query'],
      categoryId = json['categoryId'],
      colorIds = json['colorIds'];

  ItemSearchRequest({this.query, this.categoryId, this.colorIds});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    // query가 null이 아니고 빈 문자열이 아닐 때만 추가
    if (query != null && query!.isNotEmpty) {
      json['query'] = query;
    }

    // categoryId가 null이 아닐 때만 추가
    if (categoryId != null) {
      json['categoryId'] = categoryId;
    }

    // colorIds가 null이 아니고 비어있지 않을 때만 추가
    if (colorIds != null && colorIds!.isNotEmpty) {
      json['colorIds'] = colorIds;
    }

    return json;
  }
}
