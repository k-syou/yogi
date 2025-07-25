import 'package:client/atoms/inputs/main_input.dart';
import 'package:client/core/constants/app_text_style.dart';
import 'package:client/pages/test/autocomplete_test_page.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Center(
        child: Column(
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AutocompleteTestPage(),
                ),
              ),
              child: Text('Autocomplete Test'),
            ),
            MainInput(
              leadingIcon: Icon(Icons.search, color: Color(0xffffffff)),
              trailingIcon: Icon(Icons.close, color: Color(0xffffffff)),
              hintText: 'Search',
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              fillColor: Colors.red,
              textStyle: AppTextStyle.bold_14(color: Colors.white),
              hintStyle: AppTextStyle.regular_14(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
