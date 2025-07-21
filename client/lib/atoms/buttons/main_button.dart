import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MainButton extends StatelessWidget {
  final Widget child;
  final Border? border;
  final double? borderRadius;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  const MainButton({
    super.key,
    required this.child,
    this.border,
    this.borderRadius,
    this.backgroundColor,
    this.onPressed,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width ?? 40,
        height: height ?? 40,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primary_1,
          borderRadius: BorderRadius.circular(borderRadius ?? 20),
          border: border ?? Border.all(color: AppColors.black, width: 1),
        ),
        child: child,
      ),
    );
  }
}
