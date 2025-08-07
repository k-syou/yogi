import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_colors.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:flutter/material.dart';

class SearchBarMolecule extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final VoidCallback? onBackPressed;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool isEnabled;
  final EdgeInsetsGeometry? padding;
  final ValueChanged<String>? onChanged;
  final String? searchText;

  const SearchBarMolecule({
    super.key,
    this.controller,
    this.hintText,
    this.onBackPressed,
    this.onSubmitted,
    this.onTap,
    this.isEnabled = true,
    this.padding,
    this.onChanged,
    this.searchText,
  });

  @override
  State<SearchBarMolecule> createState() => _SearchBarMoleculeState();
}

class _SearchBarMoleculeState extends State<SearchBarMolecule> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // controller가 제공되지 않으면 새로 생성
    _controller = widget.controller ?? TextEditingController();

    // searchText가 있으면 controller에 값을 설정
    if (widget.searchText != null && widget.searchText!.isNotEmpty) {
      _controller.text = widget.searchText!;
    }
  }

  @override
  void didUpdateWidget(SearchBarMolecule oldWidget) {
    super.didUpdateWidget(oldWidget);
    // searchText가 변경되면 controller 값도 업데이트
    if (widget.searchText != oldWidget.searchText &&
        widget.searchText != null &&
        widget.searchText!.isNotEmpty) {
      _controller.text = widget.searchText!;
    }
  }

  @override
  void dispose() {
    // 새로 생성한 controller만 dispose
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainInput(
      controller: _controller,
      isEnabled: widget.isEnabled,
      onTap: widget.onTap,
      hintText: widget.hintText ?? "무엇을 잃어버리셨나요?",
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
      onSubmitted: widget.onSubmitted,
      leadingIcon: Icon(Icons.search, size: 24),
    );
  }
}
