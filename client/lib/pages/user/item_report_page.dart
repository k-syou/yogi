import 'dart:io';
import 'package:client/core/providers/category_provider.dart';
import 'package:client/core/services/api/api_reports.dart';
import 'package:client/organisms/modals/detail_item_modal.dart';
import 'package:flutter/material.dart';
import 'package:client/core/constants/category_icons.dart';
import 'package:client/core/constants/color_palette.dart';
import 'package:client/core/utils/select_image_utils.dart';
import 'package:client/models/category_model.dart';
import 'package:client/organisms/modals/select_image_modal.dart';
import 'package:client/templates/user/item_report_template.dart';
import 'package:provider/provider.dart';

class ItemReportPage extends StatefulWidget {
  const ItemReportPage({super.key});

  @override
  State<ItemReportPage> createState() => _ItemReportPageState();
}

class _ItemReportPageState extends State<ItemReportPage> {
  final ApiReports _apiReports = ApiReports();
  int selectedCategoryIndex = -1;
  int selectedSubCategoryIndex = -1;
  int selectedSubSubCategoryIndex = -1;
  List<int> selectedColorIndexes = [];
  late TextEditingController descriptionController;

  // 이미지 관련 상태
  List<File> selectedImages = [];
  final int maxImageCount = 1; // 최대 이미지 개수
  String description = '';

  // 계층 구조 카테고리 데이터
  late List<CategoryModel> categories;

  // 메인 카테고리 아이콘 매핑
  final Map<String, Widget> categoryIcons = {};
  @override
  void initState() {
    super.initState();
    descriptionController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Provider에 안전하게 접근
    if (mounted) {
      categories = Provider.of<CategoryProvider>(
        context,
        listen: false,
      ).categories;
      for (var category in CategoryIcons().categoryIcons) {
        categoryIcons[category.koName ?? category.enName] = category.icon;
      }
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> colors = ColorPalette().colorList.map((
    color,
  ) {
    return {
      'text': color.koName,
      'icon': Icon(Icons.circle, color: Color(color.colorCode), size: 30),
    };
  }).toList();

  void goBack(BuildContext context) {
    Navigator.pop(context);
  }

  void onCategoryTap(int index) {
    setState(() {
      if (selectedCategoryIndex == index) {
        selectedCategoryIndex = -1;
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      } else {
        selectedCategoryIndex = index;
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      }
    });
  }

  void onSubCategoryTap(int index) {
    setState(() {
      if (selectedSubCategoryIndex == index) {
        selectedSubCategoryIndex = -1;
        selectedSubSubCategoryIndex = -1;
      } else {
        selectedSubCategoryIndex = index;
        selectedSubSubCategoryIndex = -1;
      }
    });
  }

  void onSubSubCategoryTap(int index) {
    setState(() {
      selectedSubSubCategoryIndex = selectedSubSubCategoryIndex == index
          ? -1
          : index;
    });
  }

  void onColorTap(int index) {
    setState(() {
      if (selectedColorIndexes.contains(index)) {
        selectedColorIndexes.remove(index);
      } else {
        selectedColorIndexes.add(index);
      }
    });
  }

  void onButtonPressed() {
    print('분실물 보기 버튼 클릭');

    String selectedCategory = selectedCategoryIndex >= 0
        ? categories[selectedCategoryIndex].title
        : '없음';

    String selectedSubCategory =
        selectedCategoryIndex >= 0 && selectedSubCategoryIndex >= 0
        ? categories[selectedCategoryIndex]
              .children[selectedSubCategoryIndex]
              .title
        : '없음';

    String selectedSubSubCategory =
        selectedCategoryIndex >= 0 &&
            selectedSubCategoryIndex >= 0 &&
            selectedSubSubCategoryIndex >= 0
        ? categories[selectedCategoryIndex]
              .children[selectedSubCategoryIndex]
              .children[selectedSubSubCategoryIndex]
              .title
        : '없음';

    List<String> tags = [];
    if (selectedCategory != '없음') {
      tags.add(selectedCategory);
    }
    if (selectedSubCategory != '없음') {
      tags.add(selectedSubCategory);
    }
    if (selectedSubSubCategory != '없음') {
      tags.add(selectedSubSubCategory);
    }

    Widget imageWidget;
    if (selectedImages.isEmpty) {
      imageWidget = Image.asset("assets/images/yogi.png");
    } else if (selectedImages.length == 1) {
      imageWidget = Image.file(selectedImages[0]);
    } else {
      imageWidget = Image.asset("assets/images/yogi.png");
    }

    showDialog(
      context: context,
      builder: (context) => DetailItemModal(
        tags: tags,
        image: imageWidget,
        infoMessage: description,
        leftButtonText: "수정하기",
        rightButtonText: "완료하기",
        onLeftButtonPressed: () {
          Navigator.pop(context);
        },
        onRightButtonPressed: () async => onSuccessReportButtonPressed(),
      ),
    );

    print('선택된 카테고리: $selectedCategory');
    print('선택된 서브 카테고리: $selectedSubCategory');
    print('선택된 서브 서브 카테고리: $selectedSubSubCategory');
    print(
      '선택된 색상: ${selectedColorIndexes.isNotEmpty ? selectedColorIndexes.map((i) => colors[i]['text']).join(', ') : '없음'}',
    );
    print('선택된 이미지 개수: ${selectedImages.length}');
    for (int i = 0; i < selectedImages.length; i++) {
      print('이미지 ${i + 1}: ${selectedImages[i].path}');
    }
  }

  void onSuccessReportButtonPressed() async {
    try {
      // 로딩 표시
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 최하위 카테고리 ID 찾기
      int categoryId;
      if (selectedSubSubCategoryIndex >= 0) {
        categoryId = categories[selectedCategoryIndex]
            .children[selectedSubCategoryIndex]
            .children[selectedSubSubCategoryIndex]
            .id;
      } else if (selectedSubCategoryIndex >= 0) {
        categoryId = categories[selectedCategoryIndex]
            .children[selectedSubCategoryIndex]
            .id;
      } else if (selectedCategoryIndex >= 0) {
        categoryId = categories[selectedCategoryIndex].id;
      } else {
        throw Exception('카테고리를 선택해주세요.');
      }

      // 색상 ID 리스트 (현재는 빈 리스트)
      List<int> colorIds = [];

      // API 호출
      final result = await _apiReports.saveItemReport(
        categoryId: categoryId,
        description: description,
        colorIds: colorIds,
        images: selectedImages,
      );

      // 로딩 다이얼로그 닫기
      Navigator.pop(context);

      // 성공 메시지 표시
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('분실물 신고가 완료되었습니다.'),
          backgroundColor: Colors.green,
        ),
      );

      // 모달 닫기
      Navigator.pop(context);

      // 페이지 닫기 (선택사항)
      Navigator.pop(context);
    } catch (e) {
      // 로딩 다이얼로그 닫기
      Navigator.pop(context);

      // 에러 메시지 표시
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('분실물 신고 실패: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void onAddImagePressed() async {
    print('이미지 추가 버튼 클릭');

    // 최대 이미지 개수 체크
    if (selectedImages.length >= maxImageCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('이미지는 최대 $maxImageCount개까지 추가할 수 있습니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 이미지 선택 옵션 다이얼로그 표시
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SelectImageModal(
          onPickImagesFromGallery: _pickImagesFromGallery,
          onTakePhotoWithCamera: _takePhotoWithCamera,
        );
      },
    );
  }

  // 갤러리에서 이미지 선택
  Future<void> _pickImagesFromGallery() async {
    final imageUtils = SelectImageUtils(
      context: context,
      maxImageCount: maxImageCount - selectedImages.length,
    );

    List<File> newImages = await imageUtils.pickImagesFromGallery();

    if (newImages.isNotEmpty) {
      setState(() {
        selectedImages.addAll(newImages);
      });
    }
  }

  // 카메라로 사진 촬영
  Future<void> _takePhotoWithCamera() async {
    final imageUtils = SelectImageUtils(
      context: context,
      maxImageCount: maxImageCount - selectedImages.length,
    );

    List<File> newImages = await imageUtils.takePhotoWithCamera();

    if (newImages.isNotEmpty) {
      setState(() {
        selectedImages.addAll(newImages);
      });
    }
  }

  // 이미지 삭제
  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
    print('이미지 삭제됨: $index');
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> mainCategories = categories.map((
      category,
    ) {
      return {
        'icon': categoryIcons[category.title],
        'text': category.title,
        'category': category,
      };
    }).toList();
    return ItemReportTemplate(
      headerTitle: "내 분실물 신고하기",
      onBackPressed: () {
        Navigator.pop(context);
      },
      categories: mainCategories,
      colors: colors,
      selectedCategoryIndex: selectedCategoryIndex,
      selectedSubCategoryIndex: selectedSubCategoryIndex,
      selectedSubSubCategoryIndex: selectedSubSubCategoryIndex,
      selectedColorIndexes: selectedColorIndexes,
      onCategoryTap: (index) => onCategoryTap(index),
      onSubCategoryTap: (index) => onSubCategoryTap(index),
      onSubSubCategoryTap: (index) => onSubSubCategoryTap(index),
      onColorTap: (index) => onColorTap(index),
      onAddImagePressed: () => onAddImagePressed(),
      descriptionController: descriptionController,
      onDescriptionChanged: (value) {
        setState(() {
          description = value;
          // descriptionController.text = value;
        });
      },
      selectedImages: selectedImages,
      onRemoveImage: (index) => _removeImage(index),
      buttonText: "내 분실물 신고하기",
      onButtonPressed: () => onButtonPressed(),
    );
  }
}
