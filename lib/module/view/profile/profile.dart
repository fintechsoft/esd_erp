import 'package:esderp/widgets/menu_drawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/assets_path.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/auth_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AuthController auth = Get.find();
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        Column(
          children: [
            getVerticalSpace(40),
            Image.asset(logo),
            getVerticalSpace(20),
            Text(
              auth.authModel.value.user!.username!,
              style: GoogleFonts.jost(
                fontSize: getTextSize(24),
                fontWeight: FontWeight.w700,
                color: kDark,
              ),
            ),
            getVerticalSpace(5),
            Text(
              auth.authModel.value.user!.email!,
              style: GoogleFonts.jost(
                fontSize: getTextSize(14),
                fontWeight: FontWeight.w400,
                color: kLightText,
              ),
            ),
            getVerticalSpace(30),
            const Divider(),
            getVerticalSpace(15),
            DrawerItem(
              title: "Sign Out",
              icon: logoutIcon,
              textColor: kRed,
              press: () {
                final box = GetStorage();
                auth.isUserExists(false);
                box.write('token', null);
                box.write('id', null);
                auth.authModel(null);
                Get.back();
              },
            ),
          ],
        ),
      ],
    );
  }
}
