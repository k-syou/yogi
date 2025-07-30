import 'package:client/atoms/boxes/divider_line.dart';
import 'package:client/atoms/texts/content_text.dart';
import 'package:client/atoms/texts/sub_title_text.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/templates/common/basic_template.dart';
import 'package:flutter/material.dart';

class MyPageTemplate extends StatefulWidget {
  const MyPageTemplate({super.key});

  @override
  State<MyPageTemplate> createState() => _MyPageTemplateState();
}

class _MyPageTemplateState extends State<MyPageTemplate> {
  int selectedIndex = 0;
  final List<String> tabs = ["개인정보 관리", "내가 등록한 물건", "알림"];

  @override
  Widget build(BuildContext context) {
    return BasicTemplate(
      title: "마이",
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            SizedBox(height: 30),
            // 전환 탭
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ...tabs.asMap().entries.map(
                  (entry) => GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = entry.key;
                      });
                    },
                    child: Container(
                      width: 100,
                      padding: EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: selectedIndex == entry.key
                                ? AppColors.black
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Center(
                        child: SubTitleText(
                          text: tabs[entry.key],
                          textStyle: AppTextStyle.subTitle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (selectedIndex == 0)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ContentText(
                          text: "이름",
                          textStyle: AppTextStyle.bodyMedium(
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        ContentText(text: "아맞다"),
                      ],
                    ),
                    DividerLine(padding: EdgeInsets.symmetric(vertical: 12)),
                    GestureDetector(
                      onTap: () {},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ContentText(
                            text: "본인 인증",
                            textStyle: AppTextStyle.bodyMedium(
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ),
                    ),
                    DividerLine(padding: EdgeInsets.symmetric(vertical: 12)),
                    GestureDetector(
                      onTap: () {},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ContentText(
                            text: "비밀번호 재설정",
                            textStyle: AppTextStyle.bodyMedium(
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ),
                    ),
                    DividerLine(padding: EdgeInsets.symmetric(vertical: 12)),
                    GestureDetector(
                      onTap: () {},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ContentText(
                            text: "회원 탈퇴",
                            textStyle: AppTextStyle.bodyMedium(
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (selectedIndex == 1)
              Expanded(
                child: ListView.separated(
                  separatorBuilder: (context, index) => SizedBox(height: 8),
                  itemCount: 10,
                  itemBuilder: (context, index) =>
                      Container(height: 100, color: Colors.blue),
                ),
              )
            else if (selectedIndex == 2)
              Expanded(
                child: ListView.separated(
                  separatorBuilder: (context, index) => SizedBox(height: 8),
                  itemCount: 10,
                  itemBuilder: (context, index) =>
                      Container(height: 100, color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
