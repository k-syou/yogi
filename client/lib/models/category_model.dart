class CategoryModel {
  final int id;
  final int? depth;
  final String title;
  final int? parentId;
  final List<CategoryModel> children;

  CategoryModel({
    required this.id,
    this.depth,
    required this.title,
    this.parentId,
    this.children = const [],
  });

  CategoryModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      depth = json['depth'] ?? 0,
      title = json['title'],
      parentId = json['parentId'],
      children = json['children'] != null
          ? (json['children'] as List<dynamic>)
                .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : [];
}
