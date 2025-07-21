import 'package:client/atoms/cards/image_card.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/organisms/home/home_register_item_button.dart';
import 'package:client/organisms/home/home_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Text("싸피님, 안녕하세요!\n물건을 잃어버리셨나요??"),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Container(decoration: BoxDecoration()),
            ),
            ImageCard(
              imageUrl: "https://picsum.photos/200/300",
              width: 250,
              height: 250,
              borderRadius: 30,
              border: Border.all(color: AppColors.black, width: 1),
              backgroundColor: AppColors.primary_1,
            ),
            HomeSnackBar(
              content: "분실한 물건을 찾은거 같아요!!",
              icon: Iconify(Mdi.bell_outline, color: AppColors.black, size: 24),
            ),
            HomeRegisterItemButton(),
          ],
        ),
      ),
    );
  }
}
