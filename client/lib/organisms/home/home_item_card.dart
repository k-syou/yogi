import 'dart:ui';

import 'package:client/atoms/buttons/main_button.dart';
import 'package:client/atoms/cards/image_card.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

class HomeItemCard extends StatelessWidget {
  final ImageProvider imageProvider;
  final String date;
  final String category;
  final VoidCallback? onTap;
  const HomeItemCard({
    super.key,
    required this.imageProvider,
    required this.date,
    required this.category,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ImageCard(
      imageProvider: imageProvider,
      width: 250,
      height: 250,
      border: Border.all(color: AppColors.black, width: 2),
      borderRadius: 30,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // padding: EdgeInsets.only(top: 7, bottom: 16, left: 20, right: 10),
            height: 93,
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha(150),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 7,
                    bottom: 16,
                    left: 20,
                    right: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Date", style: AppTextStyle.regular_10()),
                              Text(date, style: AppTextStyle.bold_14()),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Category",
                                style: AppTextStyle.regular_10(),
                              ),
                              Text(category, style: AppTextStyle.bold_14()),
                            ],
                          ),
                        ],
                      ),
                      Transform.translate(
                        offset: Offset(0, 10),
                        child: MainButton(
                          border: Border.all(color: AppColors.black, width: 1),
                          borderRadius: 20,
                          backgroundColor: AppColors.white.withAlpha(150),
                          width: 84,
                          height: 37,
                          onPressed: onTap,
                          child: Center(
                            child: Text(
                              "Take this",
                              style: AppTextStyle.bold_14(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
