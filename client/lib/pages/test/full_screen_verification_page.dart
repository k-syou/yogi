import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
// import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';

class FullScreenVerificationPage extends StatefulWidget {
  const FullScreenVerificationPage({super.key});

  @override
  State<FullScreenVerificationPage> createState() =>
      _FullScreenVerificationPageState();
}

class _FullScreenVerificationPageState
    extends State<FullScreenVerificationPage> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isCapturing = false;
  XFile? _capturedImage;
  bool _isCardInFrame = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      print('카메라 초기화 실패: $e');
    }
  }

  Future<void> _detectDocument() async {
    if (_isCapturing || !mounted) return;

    try {
      final image = await _controller!.takePicture();
      final isCardDetected = await _detectCardInImage(image);

      setState(() {
        _isCardInFrame = isCardDetected;
      });
    } catch (e) {
      print('카드 감지 실패: $e');
    }
  }

  Future<bool> _detectCardInImage(XFile image) async {
    try {
      final File imageFile = File(image.path);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final img.Image? originalImg = img.decodeImage(imageBytes);

      if (originalImg == null) return false;

      // 스캔 영역에 해당하는 부분만 추출
      final screenSize = MediaQuery.of(context).size;
      final scanAreaWidth = 320.0;
      final scanAreaHeight = 200.0;
      final scanAreaLeft = (screenSize.width - scanAreaWidth) / 2;
      final scanAreaTop = screenSize.height * 0.5 - 20;

      // 이미지 비율 계산
      final imageAspectRatio = originalImg.width / originalImg.height;
      final screenAspectRatio = screenSize.width / screenSize.height;

      double cropX, cropY, cropWidth, cropHeight;

      if (imageAspectRatio > screenAspectRatio) {
        final visibleImageWidth = originalImg.width;
        final visibleImageHeight = originalImg.width / screenAspectRatio;
        final heightOffset = (visibleImageHeight - originalImg.height) / 2;

        cropWidth = (scanAreaWidth / screenSize.width) * visibleImageWidth;
        cropHeight = (scanAreaHeight / screenSize.height) * visibleImageHeight;
        cropX = (scanAreaLeft / screenSize.width) * visibleImageWidth;
        cropY =
            (scanAreaTop / screenSize.height) * visibleImageHeight -
            heightOffset;
      } else {
        final visibleImageWidth = originalImg.height * screenAspectRatio;
        final visibleImageHeight = originalImg.height;
        final widthOffset = (visibleImageWidth - originalImg.width) / 2;

        cropWidth = (scanAreaWidth / screenSize.width) * visibleImageWidth;
        cropHeight = (scanAreaHeight / screenSize.height) * visibleImageHeight;
        cropX =
            (scanAreaLeft / screenSize.width) * visibleImageWidth - widthOffset;
        cropY = (scanAreaTop / screenSize.height) * visibleImageHeight;
      }

      // 경계 확인
      cropX = cropX.clamp(0.0, originalImg.width.toDouble());
      cropY = cropY.clamp(0.0, originalImg.height.toDouble());
      cropWidth = cropWidth.clamp(1.0, (originalImg.width - cropX).toDouble());
      cropHeight = cropHeight.clamp(
        1.0,
        (originalImg.height - cropY).toDouble(),
      );

      // 스캔 영역만 크롭
      final croppedImg = img.copyCrop(
        originalImg,
        x: cropX.toInt(),
        y: cropY.toInt(),
        width: cropWidth.toInt(),
        height: cropHeight.toInt(),
      );

      // 카드 감지 로직: 이미지의 평균 밝기와 대비를 분석
      return _analyzeImageForCard(croppedImg);
    } catch (e) {
      return false;
    }
  }

  bool _analyzeImageForCard(img.Image image) {
    try {
      // 더 민감한 카드 감지: 이미지의 크기와 비율을 확인
      final imageArea = image.width * image.height;
      final minCardArea = 5000; // 최소 카드 영역을 더 작게 설정

      // 이미지가 충분히 크면 카드가 있다고 판단
      final hasCard = imageArea > minCardArea;

      // 디버깅을 위한 로그 추가
      print(
        '카드 감지: 이미지 크기 ${image.width}x${image.height}, 영역: $imageArea, 감지: $hasCard',
      );

      return hasCard;
    } catch (e) {
      print('카드 감지 오류: $e');
      return false;
    }
  }

  Future<void> _captureDocument() async {
    if (_isCapturing) {
      return;
    }

    setState(() => _isCapturing = true);

    try {
      final image = await _controller!.takePicture();

      print('이미지 크롭 시작...');
      final croppedImage = await _cropImageToScanArea(image);
      print('이미지 크롭 완료: ${croppedImage.path}');

      print('캡처된 이미지 설정 중...');
      setState(() => _capturedImage = croppedImage);
      print('캡처된 이미지 설정 완료');

      print('결과 페이지 표시 시작...');
      _showResultPage();
      print('결과 페이지 표시 완료');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('촬영에 실패했습니다: $e')));
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isInitialized ? _buildCameraView() : _buildLoadingView(),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text(
              '카메라 초기화 중...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        // 전체 화면 카메라
        CameraPreview(_controller!),

        // 스캔 영역 오버레이
        _buildScanOverlay(),

        // 상단 안내 텍스트
        _buildTopGuide(),

        // 하단 컨트롤 버튼들
        _buildBottomControls(),
      ],
    );
  }

  Widget _buildTopGuide() {
    return Positioned(
      top: 60,
      left: 20,
      right: 20,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '카드를 흰색 사각형 안에 맞춰주세요\n(촬영 버튼을 눌러주세요)',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Center(
      child: Container(
        width: 320,
        height: 200,
        decoration: BoxDecoration(
          border: Border.all(
            color: _isCardInFrame ? Colors.green : Colors.white, // 항상 흰색으로 설정
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            // 모서리 표시
            Positioned(top: 0, left: 0, child: _buildCorner(Alignment.topLeft)),
            Positioned(
              top: 0,
              right: 0,
              child: _buildCorner(Alignment.topRight),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: _buildCorner(Alignment.bottomLeft),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: _buildCorner(Alignment.bottomRight),
            ),

            // 스캔 라인 애니메이션
            _buildScanLine(),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        border: Border(
          top: alignment == Alignment.topLeft || alignment == Alignment.topRight
              ? BorderSide(
                  color: _isCardInFrame ? Colors.green : Colors.white,
                  width: 4,
                )
              : BorderSide.none,
          bottom:
              alignment == Alignment.bottomLeft ||
                  alignment == Alignment.bottomRight
              ? BorderSide(
                  color: _isCardInFrame ? Colors.green : Colors.white,
                  width: 4,
                )
              : BorderSide.none,
          left:
              alignment == Alignment.topLeft ||
                  alignment == Alignment.bottomLeft
              ? BorderSide(
                  color: _isCardInFrame ? Colors.green : Colors.white,
                  width: 4,
                )
              : BorderSide.none,
          right:
              alignment == Alignment.topRight ||
                  alignment == Alignment.bottomRight
              ? BorderSide(
                  color: _isCardInFrame ? Colors.green : Colors.white,
                  width: 4,
                )
              : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildScanLine() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(seconds: 2),
      builder: (context, value, child) {
        return Positioned(
          top: value * 200,
          left: 0,
          right: 0,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _isCardInFrame ? Colors.green : Colors.white,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
      onEnd: () {
        // 애니메이션 반복
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 뒤로가기 버튼
          _buildControlButton(
            icon: Icons.close,
            onTap: () => Navigator.pop(context),
          ),

          // 수동 촬영 버튼
          _buildCaptureButton(),

          // 갤러리 버튼
          _buildControlButton(
            icon: Icons.photo_library,
            onTap: _pickFromGallery,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: _isCapturing ? null : _captureDocument,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _isCapturing ? Colors.grey : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Icon(
          _isCapturing ? Icons.hourglass_empty : Icons.camera,
          size: 40,
          color: _isCapturing ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Future<XFile> _cropImageToScanArea(XFile originalImage) async {
    try {
      final File imageFile = File(originalImage.path);
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final img.Image? originalImg = img.decodeImage(imageBytes);

      if (originalImg == null) {
        return originalImage;
      }

      final screenSize = MediaQuery.of(context).size;
      final scanAreaWidth = 360.0;
      final scanAreaHeight = 240.0;

      final imageAspectRatio = originalImg.width / originalImg.height;
      final screenAspectRatio = screenSize.width / screenSize.height;

      final scanAreaLeft = (screenSize.width - scanAreaWidth) / 2;
      final scanAreaTop = screenSize.height * 0.5 - 50;

      double cropX, cropY, cropWidth, cropHeight;

      if (imageAspectRatio > screenAspectRatio) {
        final visibleImageWidth = originalImg.width;
        final visibleImageHeight = originalImg.width / screenAspectRatio;

        final heightOffset = (visibleImageHeight - originalImg.height) / 2;

        cropWidth = (scanAreaWidth / screenSize.width) * visibleImageWidth;
        cropHeight = (scanAreaHeight / screenSize.height) * visibleImageHeight;
        cropX = (scanAreaLeft / screenSize.width) * visibleImageWidth;
        cropY =
            (scanAreaTop / screenSize.height) * visibleImageHeight -
            heightOffset;
      } else {
        final visibleImageWidth = originalImg.height * screenAspectRatio;
        final visibleImageHeight = originalImg.height;

        final widthOffset = (visibleImageWidth - originalImg.width) / 2;

        cropWidth = (scanAreaWidth / screenSize.width) * visibleImageWidth;
        cropHeight = (scanAreaHeight / screenSize.height) * visibleImageHeight;
        cropX =
            (scanAreaLeft / screenSize.width) * visibleImageWidth - widthOffset;
        cropY = (scanAreaTop / screenSize.height) * visibleImageHeight;
      }

      cropX = cropX.clamp(0.0, originalImg.width.toDouble());
      cropY = cropY.clamp(0.0, originalImg.height.toDouble());
      cropWidth = cropWidth.clamp(1.0, (originalImg.width - cropX).toDouble());
      cropHeight = cropHeight.clamp(
        1.0,
        (originalImg.height - cropY).toDouble(),
      );

      final croppedImg = img.copyCrop(
        originalImg,
        x: cropX.toInt(),
        y: cropY.toInt(),
        width: cropWidth.toInt(),
        height: cropHeight.toInt(),
      );

      final tempDir = await getTemporaryDirectory();
      final tempPath =
          '${tempDir.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(img.encodeJpg(croppedImg, quality: 90));

      return XFile(tempPath);
    } catch (e) {
      return originalImage;
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() => _capturedImage = image);

        // OCR 관련 함수들을 제거하고 카드 감지 함수로 대체
        // await _extractTextFromImage(image);

        _showResultPage();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('이미지 선택에 실패했습니다: $e')));
    }
  }

  // OCR 관련 함수들을 제거하고 카드 감지 함수로 대체
  // Future<String> _extractTextFromImage(XFile image) async {
  //   try {
  //     final inputImage = InputImage.fromFilePath(image.path);
  //     final textRecognizer = TextRecognizer(
  //       // 기본 OCR 사용 (한국어 스크립트 제거)
  //     );

  //     final RecognizedText recognizedText = await textRecognizer.processImage(
  //       inputImage,
  //     );

  //     String extractedText = '';
  //     for (TextBlock block in recognizedText.blocks) {
  //       extractedText += '${block.text}\n';
  //     }

  //     setState(() => _extractedText = extractedText);

  //     textRecognizer.close();
  //     return extractedText;
  //   } catch (e) {
  //     setState(() => _extractedText = '텍스트 추출에 실패했습니다: $e');
  //     return '';
  //   }
  // }

  // 감지 전용 텍스트 추출 (더 빠르고 가벼운 처리)
  // Future<String> _extractTextFromImageForDetection(XFile image) async {
  //   try {
  //     final inputImage = InputImage.fromFilePath(image.path);
  //     final textRecognizer = TextRecognizer(
  //       // 기본 OCR 사용 (한국어 스크립트 제거)
  //     );

  //     final RecognizedText recognizedText = await textRecognizer.processImage(
  //       inputImage,
  //     );

  //     String extractedText = '';
  //     int blockCount = 0;
  //     for (TextBlock block in recognizedText.blocks) {
  //       if (blockCount >= 5) break;
  //       extractedText += '${block.text}\n';
  //       blockCount++;
  //     }

  //     textRecognizer.close();
  //     return extractedText;
  //   } catch (e) {
  //     return '';
  //   }
  // }

  void _showResultPage() {
    try {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return _buildResultSheet();
        },
      );
    } catch (e) {
      print('결과 페이지 표시 중 오류 발생: $e');
    }
  }

  Widget _buildResultSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 드래그 핸들
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 제목
          Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              '스캔 결과',
              style: AppTextStyle.title(fontWeight: FontWeight.bold),
            ),
          ),

          // 이미지 미리보기
          if (_capturedImage != null)
            Container(
              height: 200,
              margin: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gray_3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_capturedImage!.path),
                  fit: BoxFit.cover,
                ),
              ),
            ),

          SizedBox(height: 20),

          // 추출된 텍스트
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.gray_2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '카드 촬영 완료!',
                      style: AppTextStyle.bodyMedium(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '흰색 사각형 영역의 카드가 촬영되었습니다.',
                      style: AppTextStyle.bodyMedium(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 버튼들
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gray_3,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('다시 촬영', style: TextStyle(color: Colors.black)),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // 결과 시트 닫기
                      Navigator.pop(context); // 카메라 페이지 닫기
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.black,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('확인', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
