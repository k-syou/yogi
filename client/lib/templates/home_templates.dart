import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/models/home/home_item_card_model.dart';
import 'package:client/organisms/home/home_category_list.dart';
import 'package:client/organisms/home/home_item_card_list.dart';
import 'package:client/organisms/home/home_register_item_button.dart';
import 'package:client/organisms/home/home_snack_bar.dart';
import 'package:client/organisms/navigation/main_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class HomeTemplates extends StatelessWidget {
  final List<HomeItemCardModel> cardData;
  // final List<String> categoryData;
  final String mainContent;
  final String snackBarContent;
  final String registerItemButtonTitle;
  final String registerItemButtonSubTitle;
  final VoidCallback? onRegisterItemButtonTap;

  const HomeTemplates({
    super.key,
    required this.cardData,
    // required this.categoryData,
    required this.snackBarContent,
    required this.mainContent,
    required this.registerItemButtonTitle,
    required this.registerItemButtonSubTitle,
    this.onRegisterItemButtonTap = _defaultTap,
  });

  static void _defaultTap() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            spacing: 10,
            children: [
              SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(mainContent, style: AppTextStyle.bold_20()),
              ),
              HomeSnackBar(
                content: snackBarContent,
                icon: Iconify(
                  Mdi.bell_outline,
                  color: AppColors.black,
                  size: 24,
                ),
              ),
              HomeRegisterItemButton(
                title: registerItemButtonTitle,
                subTitle: registerItemButtonSubTitle,
                onTap: onRegisterItemButtonTap,
              ),
              SizedBox(height: 5),
              HomeCategoryList(),
              HomeItemCardList(cardData: cardData),
              SizedBox(height: 50),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MainNavBar(),
    );
  }
}
