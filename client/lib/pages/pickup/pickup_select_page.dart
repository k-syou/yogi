import 'package:flutter/material.dart';
import 'package:client/templates/pickup/pickup_select_template.dart';

class PickupSelectPage extends StatefulWidget {
  const PickupSelectPage({super.key});

  @override
  State<PickupSelectPage> createState() => _PickupSelectPageState();
}

class _PickupSelectPageState extends State<PickupSelectPage> {
  int? selectedSpotIndex;
  Map<String, dynamic>? _args;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        print('🔍 ItemDetailPage - _args: $_args');
      });
    });
  }

  // 임시 스팟 데이터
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
    // {
    //   'x': 230,
    //   'y': 230,
    //   'name': '요기',
    //   'image': 'assets/images/sitting_yogi.png',
    // },
  ];

  final Offset robotPosition = const Offset(210, 220);

  void _onSpotSelected(int index) {
    setState(() {
      selectedSpotIndex = index;
    });
  }

  void _onConfirmPressed() {
    // 다음 페이지로 이동하는 로직 (현재는 로그만 출력)
    // print('=== 수령하기 페이지 이동 로그 ===');
    // print('선택된 스팟: ${spots[selectedSpotIndex!]['name']}');
    // print('스팟 주소: ${spots[selectedSpotIndex!]['address']}');
    // print('소요 시간: ${spots[selectedSpotIndex!]['time']}분');
    // print('다음 페이지로 이동 예정...');
    // print('================================');

    Navigator.pushNamed(
      context,
      '/pickup-tracking',
      arguments: {
        'spot': spots[selectedSpotIndex!],
        'itemId': _args?['itemId'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PickupSelectTemplate(
      title: "수령하기",
      onBackPressed: () => Navigator.pop(context),
      spots: spots,
      selectedSpotIndex: selectedSpotIndex,
      onSpotSelected: _onSpotSelected,
      onConfirmPressed: selectedSpotIndex != null ? _onConfirmPressed : null,
      robotPosition: robotPosition,
    );
  }
}
