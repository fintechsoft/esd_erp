import 'package:esderp/core/auth/auth_page.dart';
import 'package:esderp/module/view/land.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/assets_path.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/app_controller.dart';

import '../controller/auth_controller.dart';

class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  AppController appCtrl = Get.find();
  AuthController auth = Get.find();
  @override
  void initState() {
    super.initState();
    Future.delayed(3.seconds).then(
          (value) => auth.isUserExists.value
          ? Get.offAll(() => const LandPage())
          : Get.offAll(() => const AuthPage()),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (ctx, constraints) {
          return OrientationBuilder(
            builder: (ctx, orientation) {
              ResponsiveSize.init(ctx, orientation);
              return Container(
                height: constraints.maxHeight,
                width: constraints.maxWidth,
                padding: const EdgeInsets.all(50),
                decoration: const BoxDecoration(
                  // image: DecorationImage(
                  //   image: AssetImage(loginBgImage),
                  //   fit: BoxFit.cover,
                  // ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(logo,width: 400,),
                    Text(
                      "Electronics Sales Delhi",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.jost(
                        fontSize: getTextSize(30),
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                        color: Colors.black,
                      ),
                    ),
                    getVerticalSpace(8),
                    Text(
                      "Welcome you",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: getTextSize(30),
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.3,
                        height: 1.5,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
