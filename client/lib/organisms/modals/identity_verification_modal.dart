import 'package:client/atoms/buttons/sub_button.dart';
import 'package:flutter/material.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';

class IdentityVerificationModal extends StatelessWidget {
  final VoidCallback? onCancel;

  const IdentityVerificationModal({super.key, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. 타이틀
            Text(
              "본인 확인",
              style: AppTextStyle.bodyLarge(),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),

            // 2. 본인 확인 가이드 그림
            Container(
              width: double.infinity,
              height: 148,
              decoration: BoxDecoration(
                color: Color(0xFFDBDBDB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  "본인 확인 가이드 그림 추가 예정",
                  style: AppTextStyle.bodyMedium(),
                ),
              ),
            ),
            SizedBox(height: 14),

            // 3. 안내문구
            Text(
              "본인확인을 위해 그림과 같이\n요기 머리에 있는 카메라 앞에 서주세요!",
              style: AppTextStyle.bodyMedium(fontWeight: FontWeight.w400),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),

            // 4. 버튼
            SubButton(onPressed: onCancel, text: "취소"),
          ],
        ),
      ),
    );
  }
}
