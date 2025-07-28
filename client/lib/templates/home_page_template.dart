import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class HomePageTemplate extends StatelessWidget {
  final Widget homeHeader;
  final Widget homeContent;
  final Widget? backgroundImage;
  final EdgeInsetsGeometry? padding;

  const HomePageTemplate({
    super.key,
    required this.homeHeader,
    required this.homeContent,
    this.backgroundImage,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray_2,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(185),
        child: homeHeader,
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [if (backgroundImage != null) backgroundImage!, homeContent],
      ),
    );
  }
}
