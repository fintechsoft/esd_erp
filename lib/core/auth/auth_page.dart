import 'package:esderp/module/view/land.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/app_constants.dart';
import 'package:esderp/constants/assets_path.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/app_controller.dart';
import 'package:esderp/module/controller/auth_controller.dart';
import 'package:esderp/utils/helper/dialog.dart';
import 'package:esderp/widgets/account_text.dart';
import 'package:esderp/widgets/custom_button.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({Key? key}) : super(key: key);

  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  AppController appCtrl = Get.find();
  AuthController authCtrl = Get.find();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  bool isSignIn = true;
  @override
  void dispose() {
    super.dispose();
    _nameCtrl.dispose();
    _passCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, automaticallyImplyLeading: false,),
      extendBodyBehindAppBar: true,
      body: Container(
        height: ResponsiveSize.screenHeight,
        width: ResponsiveSize.screenWidth,
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 50),
        decoration: const BoxDecoration(
          // image: DecorationImage(
          //     image: AssetImage(loginBgImage), fit: BoxFit.fill),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(logo,width: 400,),
              Text(
               "Log In",
                style: GoogleFonts.jost(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  fontSize: getTextSize(36),
                ),
              ),
              Text(
                "Welcome back to ESD ERP",
                style: GoogleFonts.jost(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.3,
                  fontSize: getTextSize(18),
                ),
              ),
              getVerticalSpace(20),
            TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: buildCredentialDecoration(hintText: "Username"),
            ),
              getVerticalSpace(10),
              TextField(
                controller: _passCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: buildCredentialDecoration(hintText: "Password"),
              ),
              getVerticalSpace(10),
              Obx(
                () {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      unselectedWidgetColor: Colors.black,
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                            value: appCtrl.isRemember.value,
                            checkColor: kDark,
                            activeColor: Colors.white,
                            onChanged: (v) {
                              appCtrl.isRemember(v);
                            }),
                        getHorizontalSpace(2),
                        Text("Remember Me",
                          style: TextStyle(
                            color: Colors.black,
                            letterSpacing: 0.3,
                            fontWeight: FontWeight.w400,
                            fontSize: getTextSize(14),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              getVerticalSpace(20),
              CustomButton(
                text:'Log In',
                press: () {
                    debugPrint("Sign IN");
                    tapToSignIn();
                },
              ),
              getVerticalSpace(15),
            ],
          ),
        ),
      ),
    );
  }

  changeState() {
    if (mounted) setState(() {});
  }

  void tapToSignIn() async {
    final name = _nameCtrl.text;
    final pass = _passCtrl.text;

    if (pass.isNotEmpty&&name.isNotEmpty) {
      try {
        EasyLoading.show(status: "Please wait");
        final result = await authCtrl.userLogin(email: name, pass: pass);
        if (result) {
          EasyLoading.showSuccess("Login Successful");
          Get.offAll(() => const LandPage());
          // Get.back();
        } else {
          print("result false");
          DialogHelper.instance.showMessage(
            errorMessage: "Login Failed",
            message: "Please Check Username and Password",
          );
        }
      } catch (e) {
        // ignore: avoid_print
        print(e.toString());
        EasyLoading.dismiss();
      } finally {
        EasyLoading.dismiss();
      }
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Field can't be empty")));
    }
  }

}
