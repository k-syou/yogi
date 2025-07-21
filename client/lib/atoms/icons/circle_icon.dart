import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CircleIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? iconSize;
  final Border? border;

  const CircleIcon({
    super.key,
    required this.icon,
    this.size,
    this.iconColor,
    this.iconSize,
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
        borderRadius: BorderRadius.circular(size == null ? size! / 2 : 40 / 2),
        border: border ?? Border.all(color: AppColors.black, width: 2),
      ),
      child: Icon(
        icon,
        color: iconColor ?? AppColors.black,
        size: iconSize ?? 20,
      ),
    );
  }
}
