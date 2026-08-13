import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/api_path.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/model/product_model.dart';
import 'package:esderp/utils/helper/lazy_loader.dart';

import '../module/model/brand_model.dart';

class BrandItem extends StatelessWidget {
  const BrandItem({
    Key? key,
    this.item,
    this.press,
    this.widthSize = 160,
  }) : super(key: key);
  final BrandModel? item;
  final VoidCallback? press;
  final double? widthSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Container(
        height: getScreenHeight(168),
        width: getScreeWidth(widthSize!),
        color: const Color(0xffF8F8F8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                item?.img==null ?
                Container(
                  height: getScreenHeight(widthSize!),
                  width: getScreeWidth(160),
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Color.fromRGBO(1+Random().nextInt(255-1), 1+Random().nextInt(255-1), 1+Random().nextInt(255-1), 1),
                      borderRadius: BorderRadius.circular(7)),
                  child: Text(
                    item!.name!.substring(0,1),
                    style: TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ):
                CachedNetworkImage(
                  imageUrl: imagebaseUrl+item!.img!,
                  imageBuilder: (context, imageProvider) => Container(
                    height: getScreenHeight(160),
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
                  Positioned(
                    bottom: 0,
                    child: Container(
                      height: getScreenHeight(40),
                      width: getScreeWidth(widthSize!),
                      color: const Color(0x93f8f6f6),
                      alignment: Alignment.center,
                      child: Text(
                        item!.name!,
                        style: GoogleFonts.jost(
                          color: Colors.black,
                          fontSize: getTextSize(getScreeWidth(16)),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
