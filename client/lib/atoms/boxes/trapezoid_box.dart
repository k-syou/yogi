import 'package:client/atoms/painters/trapezoid_painter.dart';
import 'package:flutter/material.dart';

class TrapezoidBox extends StatelessWidget {
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double width;
  final double height;
  final double? topPadding;
  final double? bottomPadding;
  final bool isRightShort;
  final double borderRadius;
  final Widget? child;

  const TrapezoidBox({
    super.key,
    required this.color,
    required this.borderColor,
    required this.borderWidth,
    required this.width,
    required this.height,
    this.topPadding,
    this.bottomPadding,
    this.isRightShort = true,
    this.borderRadius = 0,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: TrapezoidPainter(
          color: color,
          borderColor: borderColor,
          borderWidth: borderWidth,
          width: width,
          height: height,
          topPadding: topPadding,
          bottomPadding: bottomPadding,
          isRightShort: isRightShort,
          borderRadius: borderRadius,
        ),
        child: child, // 내부에 다른 위젯을 배치할 수 있음
      ),
    );
  }
}
