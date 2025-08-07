class KeywordModel {
  final int id;
  final String searchKeyword;

  KeywordModel({required this.id, required this.searchKeyword});

  KeywordModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      searchKeyword = json['searchKeyword'];
}
