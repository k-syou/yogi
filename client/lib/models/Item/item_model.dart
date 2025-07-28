class ItemModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String location;
  final String updatedAt;
  final String status;
  final String category1;
  final String? category2;
  final String? category3;

  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.updatedAt,
    required this.status,
    required this.category1,
    this.category2,
    this.category3,
  });
}
