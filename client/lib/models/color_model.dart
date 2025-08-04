class ColorModel {
  final String koName;
  final String enName;
  final int colorCode;

  ColorModel({
    required this.koName,
    required this.enName,
    required this.colorCode,
  });
}

class ColorItemModel {
  final int id;
  final String colorName;
  final String hexValue;

  ColorItemModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      colorName = json['colorName'],
      hexValue = json['hexValue'];
}

class ColorsResponse {
  final List<ColorItemModel> colors;

  ColorsResponse.fromJson(List<dynamic> json)
    : colors = json.map((e) => ColorItemModel.fromJson(e)).toList();
}
