import 'package:client/atoms/buttons/sub_button.dart';
import 'package:client/core/services/api/api_items.dart';
import 'package:client/core/services/api/api_pickup.dart';
import 'package:client/models/item_model.dart';
import 'package:client/molecules/buttons/button_group.dart';
import 'package:client/molecules/modals/basic_modal.dart';
import 'package:client/organisms/modals/two_button_modal.dart';
import 'package:flutter/material.dart';
import 'package:client/templates/pickup/pickup_tracking_page_template.dart';
import 'package:client/organisms/modals/identity_verification_modal.dart';

class PickupTrackingPage extends StatefulWidget {
  const PickupTrackingPage({super.key});

  @override
  State<PickupTrackingPage> createState() => _PickupTrackingPageState();
}

class _PickupTrackingPageState extends State<PickupTrackingPage> {
  final double _progress = 1.6; // 진행률 (0.0 ~ 1.0)
  final double _scale = 1.0; // 드래그에 따른 크기 변화
  ItemModel? _itemData;
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _args;
  final ApiItems _apiItems = ApiItems();
  final ApiPickup _apiPickup = ApiPickup();

  // 로봇과 스팟 위치 (실제로는 API에서 받아올 데이터)
  final Offset _robotPosition = Offset(270, 240);
  final Offset _spotPosition = Offset(270, 270);

  @override
  Widget build(BuildContext context) {
    return PickupTrackingPageTemplate(
      estimatedTime: "잠시후 도착",
      robotLocation: _args?['spot']['name'] ?? '',
      itemName: _itemData?.title ?? '',

      // 이벤트 핸들러들
      onBackPressed: () => Navigator.pop(context),
      onPickupCompleted: _onPickupCompleted,
      onPickupCancelled: _onPickupCancelled,
      onSpotChanged: _onSpotChanged,
      robotPosition: _robotPosition,
      spotPosition: _spotPosition,
      progress: _progress,
      scale: _scale,
      onMapTap: _onMapTap,
    );
  }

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

  // onMapTap
  void _onMapTap() {
    print('지도 탭됨');
  }

  void showVerificationModal() async {
    print("showVerificationModal");

    showDialog(
      context: context,
      barrierDismissible: false, // 배경 탭으로 닫기 방지
      builder: (BuildContext context) {
        return IdentityVerificationModal(
          onCancel: () {
            Navigator.of(context).pop(); // 모달 닫기
          },
        );
      },
    );

    try {
      final isSuccess = await _apiPickup.pickupItem(_args?['itemId'] ?? -1);
      // final isSuccess = true;
      if (isSuccess) {
        Navigator.of(context).pop();
        showItemCheckModal();
      } else {
        Navigator.of(context).pop();
        showVerificationFailedModal();
      }
    } catch (e) {
      print('pickupItem 실패: $e');
      Navigator.of(context).pop();
      showVerificationFailedModal();
    }
  }

  void showVerificationFailedModal() async {
    print("showVerificationFailedModal");
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TwoButtonModal(
          title: '인증을 다시 시도하시겠습니까?',
          guideSection: Image.asset(
            "assets/images/failed_certification.png",
            fit: BoxFit.cover,
          ),
          onLeftButtonPressed: () {
            Navigator.of(context).pop();
            _apiPickup.cancelPickup(_args?['itemId'] ?? -1);
          },
          leftButtonText: '취소',
          onRightButtonPressed: () {
            Navigator.of(context).pop();
            _apiPickup.cancelPickup(_args?['itemId'] ?? -1);
            _onPickupCompleted();
          },
          rightButtonText: '확인',
        );
      },
    );
  }

  void showItemCheckModal() async {
    print("showItemCheckModal");
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TwoButtonModal(
          title: '보관함에서 물건을 꺼내 확인하세요.\n아맞다님의 물건이 맞나요?',
          guideSection: Image.asset(
            "assets/images/check_item_guide.png",
            fit: BoxFit.cover,
          ),
          onLeftButtonPressed: _onItemCheckCancelled,
          leftButtonText: '어..아니에요',
          onRightButtonPressed: _onItemCheckCompleted,
          rightButtonText: '네 가져갈게요',
        );
      },
    );
  }

  // 수령 완료
  void _onPickupCompleted() async {
    print('물건 수령 신청!');
    // 본인확인 모달 표시
    showVerificationModal();
  }

  void _onItemCheckCompleted() {
    print('물건 확인 완료');
    Navigator.of(context).pop();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BasicModal(
          title: '아맞다님 물건을 찾으셨군요!\n축하드려요!!!',
          guideSection: Image.asset(
            "assets/images/success_receive.png",
            fit: BoxFit.cover,
          ),
          buttonSection: SubButton(
            width: double.infinity,
            isPrimary: true,
            onPressed: _onItemCheckComplete,
            text: '확인',
          ),
        );
      },
    );
  }

  void _onItemCheckComplete() async {
    final isSuccess = await _apiPickup.pickupComplete(_args?['itemId'] ?? -1);
    if (isSuccess) {
      Navigator.of(context).pop();
      Navigator.pushNamed(context, '/');
    } else {
      print('수령 완료 신청 실패');
    }
  }

  void _onItemCheckCancelled() {
    print('물건 확인 취소');
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TwoButtonModal(
          guideSection: Image.asset(
            "assets/images/return_item_guide.png",
            fit: BoxFit.cover,
          ),
          title: '아맞다님 물건이 아니군요!\n요기입에 물건을 넣어주세요.',
          onLeftButtonPressed: () {
            Navigator.of(context).pop();
          },
          leftButtonText: '돌아가기',
          onRightButtonPressed: () {
            Navigator.of(context).pop();
          },
          rightButtonText: '확인',
        );
      },
    );
  }

  // 수령 취소
  void _onPickupCancelled() {
    print('수령 취소됨');
    _apiPickup.cancelPickup(_args?['itemId'] ?? -1);
    Navigator.pop(context);
  }

  // 스팟 변경
  void _onSpotChanged() {
    print('스팟 변경 요청');
    Navigator.pushNamed(context, '/pickup-select');
  }
}
