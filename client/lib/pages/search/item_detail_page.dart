import 'package:client/core/services/api/api_items.dart';
import 'package:client/models/category_model.dart';
import 'package:client/models/item_model.dart';
import 'package:client/templates/search/item_detail_page_template.dart';
import 'package:flutter/material.dart';

class ItemDetailPage extends StatefulWidget {
  const ItemDetailPage({super.key});

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  final ApiItems _apiItems = ApiItems();
  ItemModel? _itemData;
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _args;

  List<Map<String, dynamic>> spots = [
    {
      'x': 255,
      'y': 200,
      'name': '스팟 1',
      'image': 'assets/images/default_spot.png',
    },
    {
      'x': 100,
      'y': 240,
      'name': '스팟 2',
      'image': 'assets/images/default_spot.png',
    },
    {
      'x': 110,
      'y': 70,
      'name': '스팟 3',
      'image': 'assets/images/default_spot.png',
    },
    {
      'x': 20,
      'y': 150,
      'name': '스팟 4',
      'image': 'assets/images/default_spot.png',
    },
    {
      'x': 275,
      'y': 120,
      'name': '스팟 5',
      'image': 'assets/images/default_spot.png',
    },
    {
      'x': 230,
      'y': 230,
      'name': '요기',
      'image': 'assets/images/sitting_yogi.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        print('🔍 ItemDetailPage - _args: $_args');
      });
      _loadItemDetail();
    });
  }

  void _loadItemDetail() async {
    try {
      // arguments에서 itemId 가져오기
      final int itemId = _args?['itemId'] ?? -1;
      print('🔍 ItemDetailPage - itemId: $itemId');

      if (itemId == -1) {
        setState(() {
          _errorMessage = '올바르지 않은 아이템 ID입니다.';
          _isLoading = false;
        });
        return;
      }

      final itemData = await _apiItems.getItemDetail(itemId);
      setState(() {
        _itemData = itemData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '데이터를 불러오는데 실패했습니다: $e';
        _isLoading = false;
      });
    }
  }

  String _getCategoryText(CategoryModel category) {
    if (category.children.isEmpty) {
      return category.title;
    } else {
      return '${category.title} > ${_getCategoryText(category.children[0])}';
    }
  }

  void _onBackPressed(BuildContext context) {
    Navigator.pop(context);
  }

  // void _onPickupOptionTap() {
  //   print('수령 옵션 선택');
  //   // TODO: 수령 옵션 선택 로직 구현
  // }

  void _onRequestPickup() {
    // print('물건 수령 신청하기 버튼 클릭');
    Navigator.pushNamed(
      context,
      '/pickup',
      arguments: {'itemId': _args?['itemId']},
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _onBackPressed(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadItemDetail,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    if (_itemData == null) {
      return const Scaffold(body: Center(child: Text('데이터가 없습니다.')));
    }

    // API에서 가져온 실제 데이터 사용
    final String imagePath = _itemData!.imageUrl;
    final String title = _itemData!.title;
    final String category = _getCategoryText(_itemData!.category!);
    final String pickupInfo =
        '${_itemData!.foundLocation}\n${_itemData!.registeredDate}';
    final String pickupLocation = _itemData!.foundLocation;

    final List<Map<String, dynamic>> pickupOptions = [
      {
        'title': '요기와 만나는 수령 스팟',
        'icon': Image.asset("assets/images/default_spot.png", height: 24),
      },
      {
        'title': '전달 로봇 요기',
        'icon': Image.asset("assets/images/sitting_yogi.png", width: 24),
      },
    ];

    return ItemDetailPageTemplate(
      imagePath: imagePath,
      title: title,
      category: category,
      pickupInfo: pickupInfo,
      pickupLocation: pickupLocation,
      pickupOptions: pickupOptions,
      onBackPressed: () => _onBackPressed(context),
      onRequestPickup: _onRequestPickup,
      spots: spots,
    );
  }
}
