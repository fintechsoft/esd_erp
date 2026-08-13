import 'package:esderp/module/controller/customer_controller.dart';
import 'package:esderp/module/controller/dashboard_controller.dart';
import 'package:esderp/module/controller/order_detail_controller.dart';
import 'package:esderp/module/controller/order_list_controller.dart';
import 'package:esderp/module/controller/product_controller.dart';
import 'package:esderp/module/controller/purchase_controller.dart';
import 'package:get/get.dart';
import 'package:esderp/module/controller/app_controller.dart';
import 'package:esderp/module/controller/auth_controller.dart';
import 'package:esderp/module/controller/data_controller.dart';

class AppBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => AppController(),fenix: true);
    Get.lazyPut<AuthController>(() => AuthController(),fenix: true);
    Get.lazyPut<DataController>(() => DataController(),fenix: true);
    Get.lazyPut<OrderController>(() => OrderController(),fenix: true);
    Get.lazyPut<OrderDetailController>(() => OrderDetailController(),fenix: true);
    Get.lazyPut<OrderDetailController>(() => OrderDetailController(),fenix: true);
    Get.lazyPut<CustomerController>(() => CustomerController(),fenix: true);
    Get.lazyPut<ProductController>(() => ProductController(),fenix: true);
    Get.lazyPut<DashboardController>(() => DashboardController(),fenix: true);
    Get.lazyPut<PurchaseController>(() => PurchaseController(),fenix: true);

  }
}
