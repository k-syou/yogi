import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MainIconButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final double? iconSize;
  final Border? border;
  final double? borderRadius;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  const MainIconButton({
    super.key,
    required this.icon,
    this.iconColor,
    this.iconSize,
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
        child: Icon(
          icon,
          color: iconColor ?? AppColors.black,
          size: iconSize ?? 20,
        ),
      ),
    );
  }
}
