import 'package:esderp/module/view/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:esderp/config/app_theme.dart';
import 'package:esderp/utils/helper/app_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
    ),
  );
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ESD ERP',
      theme: AppTheme.instance.themeData(),
      debugShowCheckedModeBanner: false,
      initialBinding: AppBinding(),
      home: const Splash(), // ← use home instead of initialRoute
      defaultTransition: Transition.cupertino,
      builder: EasyLoading.init(),
    );
  }
}
