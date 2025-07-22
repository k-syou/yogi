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
    this.borderRadius = 20,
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
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primary_1,
          borderRadius: BorderRadius.circular(borderRadius ?? 0),
          border: border,
        ),
        child: child,
      ),
    );
  }
}
