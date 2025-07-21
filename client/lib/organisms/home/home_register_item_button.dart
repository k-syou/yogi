import 'package:client/atoms/boxes/border_box.dart';
import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class HomeRegisterItemButton extends StatelessWidget {
  const HomeRegisterItemButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          BorderBox(
            alignment: Alignment.topLeft,
            width: 320,
            height: 160,
            padding: EdgeInsets.only(top: 30, bottom: 20, left: 20, right: 20),
            backgroundColor: AppColors.primary_1,
            border: Border.all(color: AppColors.black, width: 1.64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "분실물 등록하기",
                  style: AppTextStyle.medium_20(AppColors.black),
                ),
                Text(
                  "consectetur.",
                  style: AppTextStyle.regular_12(AppColors.secondary_2),
                ),
                Spacer(),
                MainButton(
                  width: 42,
                  height: 42,
                  borderRadius: 10,
                  backgroundColor: AppColors.white,
                  child: Center(
                    child: Iconify(
                      Mdi.arrow_forward,
                      color: AppColors.black,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: -15,
            right: 28,
            child: Image.asset("assets/images/yogi.png", width: 123),
          ),
        ],
      ),
    );
  }
}
