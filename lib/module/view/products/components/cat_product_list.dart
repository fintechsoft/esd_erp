import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/app_controller.dart';
import 'package:esderp/module/controller/data_controller.dart';
import 'package:esderp/utils/helper/lazy_loader.dart';
import 'package:esderp/widgets/product_item.dart';

class CatAllProduct extends StatelessWidget {
  const CatAllProduct({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DataController data = Get.find();
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 15),
      color: const Color(0xffFFFFFF),
      child: Column(
        children: [
          Obx(() {
            if (data.isLoading.value) {
              return Wrap(
                spacing: 15,
                runSpacing: 15,
                alignment: WrapAlignment.center,
                children: List.generate(4, (index) {
                  return SizedBox(
                    height: getScreenHeight(200),
                    width: getScreeWidth(160),
                    child: const ShimmerLoader(),
                  );
                }),
              );
            }
            if (data.catproductData.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    "Product Not Available!",
                    style: GoogleFonts.rubik(
                      fontSize: getTextSize(14),
                      color: kLightText,
                    ),
                  ),
                ),
              );
            } else {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  alignment: WrapAlignment.start,
                  children: List.generate(
                      data.catproductData.length , (index) {
                                    return ProductItem(
                                      item: data.catproductData[index],
                                      press: () {
                                        data.productDetails(data.catproductData[index]);
                                       // Get.toNamed(AppRoute.detailsPage);
                                      },
                                    );
                  }),
                ),
              );
            }
          }),
        ],
      ),
    );
  }
  // @override
  // Widget build(BuildContext context) {
  //   AppController appCtrl = Get.find();
  //   DataController data = Get.find();
  //   return ExpandablePageView.builder(
  //     itemCount: data.categoryList.length,
  //     controller: appCtrl.productPageCtrl,
  //     onPageChanged: appCtrl.productTabIndex,
  //     animationDuration: 500.milliseconds,
  //     animationCurve: Curves.ease,
  //     physics: const NeverScrollableScrollPhysics(),
  //     itemBuilder: (ctx, index) {
  //       return Obx(() {
  //         if (data.isLoading.value) {
  //           return Wrap(
  //             spacing: 15,
  //             runSpacing: 15,
  //             alignment: WrapAlignment.center,
  //             children: List.generate(4, (index) {
  //               return SizedBox(
  //                 height: getScreenHeight(250),
  //                 width: getScreeWidth(165),
  //                 child: const ShimmerLoader(),
  //               );
  //             }),
  //           );
  //         }
  //         if (data.categoryItems.isEmpty) {
  //           return Center(
  //             child: Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 15),
  //               child: Text(
  //                 "Products Not Available!",
  //                 style: GoogleFonts.rubik(
  //                   fontSize: getTextSize(14),
  //                   color: kLightText,
  //                 ),
  //               ),
  //             ),
  //           );
  //         } else {
  //           return Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 15),
  //             child: Wrap(
  //               spacing: 15,
  //               runSpacing: 15,
  //               alignment: WrapAlignment.start,
  //               children: List.generate(
  //                   data.categoryItems.length < 4
  //                       ? data.categoryItems.length
  //                       : 4, (index) {
  //                 return ProductItem(
  //                   item: data.categoryItems[index],
  //                   press: () {
  //                     data.productDetails(data.categoryItems[index]);
  //                     Get.toNamed(AppRoute.detailsPage);
  //                   },
  //                 );
  //               }),
  //             ),
  //           );
  //         }
  //       });
  //     },
  //   );
  // }
}
