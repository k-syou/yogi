import 'package:flutter/material.dart';

/// 0~1 사이의 opacity 값을 받아 alpha가 적용된 Color를 반환합니다.
Color withOpacityValue(Color color, double opacity) {
  if (opacity < 0 || opacity > 1) {
    throw ArgumentError('opacity must be between 0 and 1');
  }
  return color.withAlpha((opacity * 255).toInt());
}

// #FE9696 이런 식으로 들어온 색상 코드를
// Color(0xFFFE9696) 이런 식으로 변환합니다.
int hexToInt(String hex) {
  if (hex.startsWith('#')) {
    hex = hex.substring(1);
  }
  if (hex.length == 6) {
    hex = 'FF$hex';
  }
  // print('hex: $hex');
  // print('int: ${int.parse(hex, radix: 16)}');
  return int.parse(hex, radix: 16);
}
