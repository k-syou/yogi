import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

class MainTextButton extends StatelessWidget {
  final String text;
  final Color? textColor;
  final double? textSize;
  final Border? border;
  final double? borderRadius;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
  final TextStyle? textStyle;
  final EdgeInsets? padding;

  const MainTextButton({
    super.key,
    required this.text,
    this.textColor,
    this.textSize,
    this.border,
    this.borderRadius,
    this.backgroundColor,
    this.onPressed,
    this.textStyle,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: padding ?? EdgeInsets.zero,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primary_1,
          borderRadius: BorderRadius.circular(borderRadius ?? 20),
          border: border ?? Border.all(color: AppColors.black, width: 1),
        ),
        child: Text(text, style: textStyle ?? AppTextStyle.bold_14(textColor)),
      ),
    );
  }
}
