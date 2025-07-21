import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ImageCard extends StatelessWidget {
  final Widget? child;
  final String? imageUrl;
  final double? width;
  final double? height;
  final double? borderRadius;
  final Color? backgroundColor;
  final Border? border;
  const ImageCard({
    super.key,
    this.child,
    this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 100,
      height: height ?? 100,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primary_1,
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
        border: border,
        image: imageUrl != null
            ? DecorationImage(
                image: NetworkImage(imageUrl!),
                fit: BoxFit.cover, // 이미지 비율 유지
              )
            : null,
      ),
      child: child,
    );
  }
}
