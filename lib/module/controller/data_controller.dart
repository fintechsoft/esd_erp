import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:esderp/module/model/cat_model.dart';
import 'package:esderp/module/model/product_model.dart';
import 'package:esderp/utils/services/api/data_service.dart';

import '../model/brand_model.dart';
import 'base_controller.dart';

class DataController extends GetxController with BaseController {
  RxBool isLoading = false.obs;
  RxBool orderLoading = false.obs;
  var productData = <ProductModel>[].obs;
  var catproductData = <ProductModel>[].obs;
  var category = <CatModel>[].obs;
  var brand = <BrandModel>[].obs;
  var product = <ProductModel>[].obs;
  var categoryList = <String>["All"].obs;
  var brandList = <String>["All"].obs;
  var categoryItems = <ProductModel>[].obs;
  var categorySearchItems = <ProductModel>[].obs;
  var brandItems = <ProductModel>[].obs;
  var bestSellerItems = <ProductModel>[].obs;
  var newArrivalItems = <ProductModel>[].obs;
  var onSellItems = <ProductModel>[].obs;
  var hotItems = <ProductModel>[].obs;
  var errorMsg = "".obs;
  var productDetails = ProductModel().obs;
  final box = GetStorage();
  int? userId;

  @override
  void onInit() {
    super.onInit();
    //productController();
    // categoryController();
    // brandController();
    // BrandproductController("6");
    // CategoryproductController("6");
    userId = box.read('id');
    print("user-id: $userId");
  }

  // Future productController() async {
  //   try {
  //     isLoading(true);
  //     final result = await DataService.instance.getAllProduct();
  //     // ignore: avoid_print
  //     print(result['code']);
  //     if (result['code'] == 200) {
  //       productData.assignAll(result['data']);
  //     } else {
  //       errorMsg.value = result['data'];
  //     }
  //     update();
  //   } catch (e) {
  //     handleError(e);
  //   } finally {
  //     isLoading(false);
  //   }
  // }

  // Future BrandproductController(String? brand) async {
  //   try {
  //     isLoading(true);
  //     productData.clear();
  //     final result = await DataService.instance.getBrandProduct(brand!);
  //     // ignore: avoid_print
  //     print(result['code']);
  //     if (result['code'] == 200) {
  //       productData.assignAll(result['data']);
  //     } else {
  //       errorMsg.value = result['data'];
  //     }
  //     update();
  //   } catch (e) {
  //     handleError(e);
  //   } finally {
  //     isLoading(false);
  //   }
  // }
  // Future CategoryproductController(String? category) async {
  //   try {
  //     isLoading(true);
  //     catproductData.clear();
  //     final result = await DataService.instance.getCategoryProduct(category!);
  //     // ignore: avoid_print
  //     print(result['code']);
  //     if (result['code'] == 200) {
  //       catproductData.assignAll(result['data']);
  //     } else {
  //       errorMsg.value = result['data'];
  //     }
  //     update();
  //   } catch (e) {
  //     handleError(e);
  //   } finally {
  //     isLoading(false);
  //   }
  // }
  // Future brandController() async {
  //   try {
  //     isLoading(true);
  //     final result = await DataService.instance.getBrands();
  //     print(result['data']);
  //     if (result['code'] == 200) {
  //       brand.assignAll(result['data']);
  //       brand.map((e) {
  //         brandList.add(e.name.toString());
  //       }).toList();
  //       print(result['code']);
  //     } else {
  //       errorMsg.value = result['data'];
  //     }
  //     update();
  //   } catch (e) {
  //     handleError(e);
  //   } finally {
  //     isLoading(false);
  //   }
  // }
  // Future categoryController() async {
  //   try {
  //     isLoading(true);
  //     final result = await DataService.instance.getCategory();
  //     print(result['data']);
  //     if (result['code'] == 200) {
  //       category.assignAll(result['data']);
  //       print("category ${category.length}");
  //       category.map((e) {
  //         categoryList.add(e.name.toString());
  //       }).toList();
  //     } else {
  //       errorMsg.value = result['data'];
  //     }
  //     update();
  //   } catch (e) {
  //     handleError(e);
  //   } finally {
  //     isLoading(false);
  //   }
  // }

}
