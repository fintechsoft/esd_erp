import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/api_path.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/model/product_model.dart';
import 'package:esderp/utils/helper/lazy_loader.dart';

class ProductItem extends StatelessWidget {
  const ProductItem({
    Key? key,
    this.item,
    this.press,
    this.longpress,
    this.isSelected,
    this.widthSize = 250,
  }) : super(key: key);
  final ProductModel? item;
  final VoidCallback? press;
  final VoidCallback? longpress;
  final double? widthSize;
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      onLongPress: longpress,
      child: Container(
        margin: const EdgeInsets.all(5.0),
        height: getScreenHeight(250),
        width: getScreeWidth(widthSize!),
        color: const Color(0xffF8F8F8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: imagebaseUrl+ item!.imgurl!,
                  imageBuilder: (context, imageProvider) => Container(
                    height: getScreenHeight(140),
                    width: getScreeWidth(widthSize!),
                    decoration: BoxDecoration(
                      color: const Color(0xffF8F8F8),
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  placeholder: (context, url) => const ShimmerLoader(),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
                if (isSelected==true)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              item!.title!,
              style: GoogleFonts.jost(
                fontWeight: FontWeight.w700,
                fontSize: getTextSize(10),
              ),
              textAlign: TextAlign.center,
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       Text(
            //         item!.title!,
            //         style: GoogleFonts.jost(
            //           fontWeight: FontWeight.w700,
            //           fontSize: getTextSize(10),
            //         ),
            //         textAlign: TextAlign.center,
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
