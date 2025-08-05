import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:client/core/constants/app_colors.dart';

class CameraPreviewContainer extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final VoidCallback? onCameraReady;
  final VoidCallback? onCameraError;

  const CameraPreviewContainer({
    super.key,
    this.width = double.infinity,
    this.height = 200,
    this.borderRadius,
    this.onCameraReady,
    this.onCameraError,
  });

  @override
  State<CameraPreviewContainer> createState() => _CameraPreviewContainerState();
}

class _CameraPreviewContainerState extends State<CameraPreviewContainer> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isError = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (_isDisposed) return;

    try {
      // 기존 컨트롤러가 있다면 먼저 해제
      if (_controller != null) {
        await _controller!.dispose();
        _controller = null;
      }

      // 사용 가능한 카메라 목록 가져오기
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('사용 가능한 카메라가 없습니다');
      }

      // 후면 카메라 찾기 (back camera)
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first, // 후면 카메라가 없으면 첫 번째 카메라 사용
      );

      // 카메라 컨트롤러 초기화
      _controller = CameraController(
        backCamera,
        ResolutionPreset.low, // 낮은 해상도로 설정하여 성능 향상
        enableAudio: false, // 오디오 비활성화
        imageFormatGroup: ImageFormatGroup.jpeg, // 이미지 포맷 명시
      );

      // 카메라 초기화
      await _controller!.initialize();

      if (mounted && !_isDisposed) {
        setState(() {
          _isInitialized = true;
          _isError = false;
        });
        widget.onCameraReady?.call();
      }
    } catch (e) {
      print('카메라 초기화 실패: $e');
      if (mounted && !_isDisposed) {
        setState(() {
          _isError = true;
          _isInitialized = false;
        });
        widget.onCameraError?.call();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposeCamera();
    super.dispose();
  }

  Future<void> _disposeCamera() async {
    try {
      if (_controller != null) {
        await _controller!.dispose();
        _controller = null;
      }
    } catch (e) {
      print('카메라 해제 중 오류: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
        child: _buildCameraContent(),
      ),
    );
  }

  Widget _buildCameraContent() {
    if (_isError) {
      return _buildErrorWidget();
    }

    if (!_isInitialized || _controller == null) {
      return _buildLoadingWidget();
    }

    return CameraPreview(_controller!);
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: AppColors.gray_3,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.black),
            SizedBox(height: 16),
            Text(
              '카메라 초기화 중...',
              style: TextStyle(color: AppColors.black, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: AppColors.gray_3,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, size: 48, color: AppColors.gray_1),
            SizedBox(height: 16),
            Text(
              '카메라를 사용할 수 없습니다',
              style: TextStyle(color: AppColors.gray_1, fontSize: 14),
            ),
            SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  _isError = false;
                  _isInitialized = false;
                });
                _initializeCamera();
              },
              child: Text(
                '다시 시도',
                style: TextStyle(color: AppColors.black, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
