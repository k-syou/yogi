import 'package:client/atoms/buttons/icon_button.dart';
import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

class SearchBarMolecule extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final VoidCallback? onBackPressed;
  final VoidCallback? onFilterPressed;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool isEnabled;
  final EdgeInsetsGeometry? padding;

  const SearchBarMolecule({
    super.key,
    this.controller,
    this.hintText,
    this.onBackPressed,
    this.onFilterPressed,
    this.onSubmitted,
    this.onTap,
    this.isEnabled = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          IconButtonAtom(
            icon: Icons.arrow_back_ios_new,
            onPressed: onBackPressed,
            backgroundColor: AppColors.white,
          ),
          SizedBox(width: 12),
          Expanded(
            child: MainInput(
              controller: controller,
              isEnabled: isEnabled,
              onTap: onTap,
              leadingIcon: Icon(Icons.search, size: 24),
              hintText: hintText ?? "무엇을 잃어버리셨나요?",
              hintStyle: AppTextStyle.regular_14(color: Colors.grey),
              fillColor: AppColors.white,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              onSubmitted: onSubmitted,
            ),
          ),
          if (onFilterPressed != null) ...[
            SizedBox(width: 6),
            IconButtonAtom(
              icon: Icons.filter_list,
              onPressed: onFilterPressed,
              backgroundColor: AppColors.white,
            ),
          ],
        ],
      ),
    );
  }
}
