import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BorderBox extends StatelessWidget {
  final Widget? child;
  final double? borderRadius;
  final Color? backgroundColor;
  final Border? border;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final Alignment? alignment;
  final Gradient? gradient;

  const BorderBox({
    super.key,
    this.child,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.padding,
    this.width,
    this.height,
    this.alignment,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      width: width,
      height: height,
      padding: padding ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius ?? 10),
        border: border,
      ),
      child: child,
    );
  }
}
