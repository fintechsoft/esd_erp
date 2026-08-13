import 'package:esderp/module/view/dashboard/DashboardPage.dart';
import 'package:esderp/module/view/purchase/purchase_list_page.dart';
import 'package:flutter/material.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/core/account.dart';

import 'package:esderp/module/view/category/category.dart';
import 'package:esderp/module/view/home/home.dart';

import '../module/view/search/searchpage.dart';

List<Widget> screenPages = [
  const DashboardPage(),
  const HomePage(),
  const CategoryPage(),
  const SearchPage(),
  const PurchaseListPage(),
  const AccountPage(),
];

List<Color> itemColor = [
  kPrimary,
  kBrownColor,
  kGreyIcon,
];

InputDecoration buildCredentialDecoration({@required hintText, icon}) {
  var outlineInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(0),
    borderSide: const BorderSide(
      width: 0.5,
      color: kPrimary,
    ),
  );
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: const Color(0xffAFAFAF),
      fontWeight: FontWeight.w400,
      fontSize: getTextSize(16),
    ),
    fillColor: const Color(0xff141414).withOpacity(0.7),
    filled: true,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    enabledBorder: outlineInputBorder,
    border: outlineInputBorder,
    focusedBorder: outlineInputBorder.copyWith(
      borderSide: const BorderSide(
        color: kPrimary,
        width: 0.5,
      ),
    ),
  );
}
