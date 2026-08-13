import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
//import 'package:fluttertoast/fluttertoast.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/module/model/product_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/api_path.dart';
import '../../../constants/app_color.dart';
import '../../../constants/size.dart';
import '../../../utils/helper/lazy_loader.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/custom_button.dart';
import 'package:image/image.dart' as img;

class ProductDetails extends StatefulWidget {
ProductModel product;
ProductDetails({Key? key,required this.product}) : super(key: key);
@override
_ProductDetailsState createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  Map<int, bool> sharingStatusMap = {};
  Map<int, bool> sharingPriceStatusMap = {};
  bool isLoading = false;
  Future<void> _shareImageWithText(String? imagePath, String text,List<Sizeprice>? Sizepricelist) async {
    setState(() {
      isLoading=true;
    });
    final textImage = await _addTextToImage(imagePath!, text,Sizepricelist);
    setState(() {
      isLoading=false;
    });
    // Share.shareFiles([textImage.path]);
    await Share.shareXFiles([XFile(textImage.path)], text: 'Check out this Product');
  }
  Future<void> _saveImageWithText(
      String? imagePath, String text, List<Sizeprice>? Sizepricelist) async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      // Create the image with text (assumed to return a File)
      final File textImage =
      await _addTextToImage(imagePath!, text, Sizepricelist);

      if (!await textImage.exists()) {
        if (mounted) setState(() => isLoading = false);
        // Fluttertoast.showToast(
        //   msg: 'Failed to create image',
        //   gravity: ToastGravity.CENTER,
        // );
        print('Text image file not found: ${textImage.path}');
        return;
      }

      // Save to gallery — no return value
      await Gal.putImage(textImage.path, album: 'LekhuApp');

      if (mounted) setState(() => isLoading = false);

      // Fluttertoast.showToast(
      //   msg: 'Image saved to gallery',
      //   toastLength: Toast.LENGTH_LONG,
      //   gravity: ToastGravity.CENTER,
      //   timeInSecForIosWeb: 1,
      //   backgroundColor: Colors.red,
      //   textColor: Colors.white,
      //   fontSize: 16.0,
      // );

      print('Image saved to gallery: ${textImage.path}');
    } catch (e, st) {
      if (mounted) setState(() => isLoading = false);

      // Fluttertoast.showToast(
      //   msg: 'Failed to save image',
      //   toastLength: Toast.LENGTH_SHORT,
      //   gravity: ToastGravity.CENTER,
      // );

      print('Error saving image to gallery: $e\n$st');
    }
  }

  Future<File> _addTextToImage(String imagePath, String text,List<Sizeprice>? Sizepricelist) async {
    // Load the image from the network
    final ByteData imageData = await NetworkAssetBundle(Uri.parse(imagePath)).load('');
    final img.Image baseImage = img.decodeImage(imageData.buffer.asUint8List())!;

    // Draw text on the image
    final int fontSize = 40;
    final int padding = 16;
    int textHeight = fontSize + (padding * 2);
    final colore = img.ColorInt32.rgba(0, 0, 0, 100);
    final img.Image finalImage = img.copyResize(baseImage, width: baseImage.width, height: baseImage.height + textHeight);
    int textw=0;
    for (int i = 0; i < Sizepricelist!.length; i++) {
      int j=i+1;
      if(sharingStatusMap[Sizepricelist[i].id]==true) {
        Sizeprice sizePrice = Sizepricelist[i];
        int textH = textHeight * j;
        img.fillRect(finalImage, x1: 0, y1: finalImage.height - textH, x2: finalImage.width, y2: finalImage.height - textw, color: colore,alphaBlend: false,);
        img.drawString(finalImage, text + " " + sizePrice.size!, font: img.arial48,x: padding+5,y: finalImage.height - textH + padding );
        if (sharingPriceStatusMap[sizePrice.id] == true)
          img.drawString(finalImage, "Rs." + sizePrice.price!, font: img.arial48,x: finalImage.width - 200,y: finalImage.height - textH + padding );
        textw=textH;
      }
    }


    // Save the modified image
    final tempDir = await getTemporaryDirectory();
    final tempPath = tempDir.path;
    final String imageName = Uuid().v4()+'.png';
    final File imageFile = File('$tempPath/$imageName');
    await imageFile.writeAsBytes(img.encodePng(finalImage));
    return imageFile;
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBarHelper.instance.buildAppBar(title: widget.product.title!,),
        body: SafeArea(
          child: isLoading? Center(child: CircularProgressIndicator()):ListView(
            padding: const EdgeInsets.only(bottom: 15),
            children: [
              Container(
                color: const Color(0xffFFFFFF),
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    SizedBox(
                      height: getScreenHeight(417),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SizedBox(
                            height: getScreenHeight(417),
                            child: CachedNetworkImage(
                              imageUrl:imagebaseUrl+ widget.product.imgurl!,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                    height: getScreenHeight(417),
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                              placeholder: (context, url) =>
                              const ShimmerLoader(),
                              errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                            ),
                          ),

                        ],
                      ),
                    ),
                    getVerticalSpace(20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Brand",
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w700,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                              Text(
                                widget.product.brand!,
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w500,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                            ],
                          ),
                          getVerticalSpace(10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Design No.",
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w700,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                              Text(
                                widget.product.design!,
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w500,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                            ],
                          ),
                          getVerticalSpace(10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Color",
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w700,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                              Text(
                                widget.product.color!,
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w500,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                            ],
                          ),
                          getVerticalSpace(10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Category",
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w700,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                              Text(
                                widget.product.category!,
                                style: GoogleFonts.jost(
                                  fontWeight: FontWeight.w500,
                                  fontSize: getTextSize(18),
                                ),
                              ),
                            ],
                          ),
                          getVerticalSpace(10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width, // Set table width to device width
                              child:
                              DataTable(
                                horizontalMargin: 0,
                                columnSpacing: 2,
                                columns: [
                                  DataColumn(label: Text('Share')),
                                  DataColumn(label: Text('Size')),
                                  DataColumn(label: Text('Price')),
                                  DataColumn(label: Text('Price')),
                                ],
                                rows: _buildRows(widget.product.Sizepricelist!),
                              ),
                            ),
                          ),
                          getVerticalSpace(10),
                          Row(
                            children: [
                              CustomButton(
                                text: "Share",
                                color: kDark,
                                textColor: Colors.white,
                                width: 150,
                                press: () {
                                  _shareImageWithText(imagebaseUrl+widget.product.imgurl!,widget.product.design!+" "+widget.product.brand!,widget.product.Sizepricelist);
                                },
                              ),
                              getHorizontalSpace(5),
                              CustomButton(
                                text: "Save",
                                color: kBrownColor,
                                textColor: Colors.white,
                                width: 150,
                                press: () {
                                  _saveImageWithText(imagebaseUrl+widget.product.imgurl!,widget.product.design!+" "+widget.product.brand!,widget.product.Sizepricelist);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )

            ],
          ),
        ));
  }
  List<DataRow> _buildRows(List<Sizeprice> sizePricesList) {
    return sizePricesList.map((sizePrice) {
      return DataRow(
        cells: [
          DataCell( CupertinoSwitch(
            value: sharingStatusMap[sizePrice.id] ?? false,
            // You can set the initial value based on selection
            onChanged: (value) {
              setState(() {
                sharingStatusMap[sizePrice.id!] = value;
                sharingPriceStatusMap[sizePrice.id!] = value;
              });
            },
          ),),
          DataCell(Text(sizePrice.size ?? '')),
          DataCell( CupertinoSwitch(
            value: sharingPriceStatusMap[sizePrice.id] ?? false,
            // You can set the initial value based on selection
            onChanged: (value) {
              setState(() {
                sharingPriceStatusMap[sizePrice.id!] = value;
              });
            },
          ),),
          DataCell(Text(sizePrice.price ?? '')),
        ],
      );
    }).toList();
  }

}
