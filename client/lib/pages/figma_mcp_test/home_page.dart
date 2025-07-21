import 'package:client/atoms/buttons/main_icon_button.dart';
import 'package:client/atoms/buttons/main_text_button.dart';
import 'package:client/atoms/icons/circle_icon.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // int _selectedBottomNavIndex = 0;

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
            CircleIcon(
              icon: Icons.alarm,
              size: 40,
              backgroundColor: AppColors.secondary_2,
              iconColor: AppColors.black,
              iconSize: 20,
              border: Border.all(color: AppColors.black, width: 2),
            ),
            MainIconButton(
              icon: Icons.arrow_forward,
              iconSize: 20,
              height: 42,
              width: 42,
              borderRadius: 10,
            ),
            MainTextButton(text: "테스트", padding: EdgeInsets.all(3)),
          ],
        ),
      ),
    );
  }
}
