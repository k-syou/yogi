import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ImageCard extends StatelessWidget {
  final Widget? child;
  final ImageProvider? imageProvider;
  final double? width;
  final double? height;
  final double? borderRadius;
  final Color? backgroundColor;
  final Border? border;
  final VoidCallback? onTap;
  const ImageCard({
    super.key,
    this.child,
    this.imageProvider,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.hardEdge,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius != null
              ? BorderRadius.circular(borderRadius!)
              : BorderRadius.zero,
          border: border,
          image: imageProvider != null
              ? DecorationImage(
                  image: imageProvider!,
                  fit: BoxFit.cover, // 이미지 비율 유지
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              blurRadius: 0,
              offset: Offset(0, 3),
              blurStyle: BlurStyle.normal,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
