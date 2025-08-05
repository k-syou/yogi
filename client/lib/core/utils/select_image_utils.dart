import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:flutter/material.dart';

class SelectImageUtils {
  final int maxImageCount;
  final BuildContext context;
  final ImagePicker _picker = ImagePicker();

  SelectImageUtils({
    required this.context,
    this.maxImageCount = 1,
  }); // 기본값을 1로 설정

  // 권한 요청
  Future<bool> _requestCameraPermission() async {
    var status = await Permission.camera.status;
    if (status.isDenied) {
      status = await Permission.camera.request();
    }
    if (status.isPermanentlyDenied) {
      _showPermissionDialog('카메라');
      return false;
    }
    return status.isGranted;
  }

  Future<bool> _requestStoragePermission() async {
    // Android 13+ (API 33+)에서는 photos 권한 사용
    if (await _isAndroid13OrHigher()) {
      var photosStatus = await Permission.photos.status;
      if (photosStatus.isDenied) {
        photosStatus = await Permission.photos.request();
      }
      if (photosStatus.isPermanentlyDenied) {
        _showPermissionDialog('사진');
        return false;
      }
      return photosStatus.isGranted;
    } else {
      // Android 12 이하에서는 storage 권한 사용
      var storageStatus = await Permission.storage.status;
      if (storageStatus.isDenied) {
        storageStatus = await Permission.storage.request();
      }
      if (storageStatus.isPermanentlyDenied) {
        _showPermissionDialog('저장공간');
        return false;
      }
      return storageStatus.isGranted;
    }
  }

  // Android 13+ 버전 확인
  Future<bool> _isAndroid13OrHigher() async {
    try {
      // Android 13은 API level 33
      return await Permission.photos.isGranted ||
          await Permission.photos.request().isGranted;
    } catch (e) {
      // 권한 확인 실패 시 storage 권한 사용
      return false;
    }
  }

  // 권한 거부 시 설정으로 이동하는 다이얼로그
  void _showPermissionDialog(String permissionName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('권한 필요'),
          content: Text('$permissionName 접근 권한이 필요합니다. 설정에서 권한을 허용해주세요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('취소'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: Text('설정으로 이동'),
            ),
          ],
        );
      },
    );
  }

  // 갤러리에서 이미지 선택
  Future<List<File>> pickImagesFromGallery() async {
    try {
      // 저장소 권한 확인
      bool hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('갤러리 접근 권한이 필요합니다.'),
            backgroundColor: Colors.orange,
          ),
        );
        return [];
      }

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false, // 한 개만 선택 가능
        // allowCompression: true,
      );

      List<File> newImages = [];
      if (result != null && result.files.isNotEmpty) {
        if (result.files.first.path != null) {
          File imageFile = File(result.files.first.path!);
          newImages.add(imageFile);
        }
        print('선택된 이미지: ${newImages.length}개');
      }
      return newImages;
    } catch (e) {
      print('갤러리에서 이미지 선택 중 오류: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('이미지 선택 중 오류가 발생했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return [];
    }
  }

  // 카메라로 사진 촬영
  Future<List<File>> takePhotoWithCamera() async {
    try {
      // 카메라 권한 확인
      bool hasPermission = await _requestCameraPermission();
      if (!hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('카메라 접근 권한이 필요합니다.'),
            backgroundColor: Colors.orange,
          ),
        );
        return [];
      }

      // 카메라로 사진 촬영
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      List<File> newImages = [];
      if (photo != null) {
        File imageFile = File(photo.path);
        newImages.add(imageFile);
        print('카메라로 촬영된 이미지 추가됨');
      }
      return newImages;
    } catch (e) {
      print('카메라 촬영 중 오류: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('카메라 촬영 중 오류가 발생했습니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return [];
    }
  }
}
