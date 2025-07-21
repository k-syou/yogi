import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CircleBox extends StatelessWidget {
  final Widget child;
  final double? size;
  final Color? backgroundColor;
  final Border? border;

  const CircleBox({
    super.key,
    required this.child,
    this.size,
    this.border,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size ?? 40,
      height: size ?? 40,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primary_1,
        borderRadius: BorderRadius.circular(size != null ? size! / 2 : 40 / 2),
        border: border ?? Border.all(color: AppColors.black, width: 2),
      ),
      child: Center(child: child),
    );
  }
}
