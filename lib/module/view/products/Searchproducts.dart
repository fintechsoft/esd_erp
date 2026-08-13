import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/widgets/app_bar.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/api_path.dart';
import '../../../constants/app_color.dart';
import '../../../constants/assets_path.dart';
import '../../../constants/size.dart';
import '../../../widgets/product_item.dart';
import '../../controller/data_controller.dart';
import '../../model/product_model.dart';
import '../details/details.dart';
import 'components/product_tab.dart';
import 'components/product_list.dart';
import 'package:image/image.dart' as img;

class Searchproducts extends StatefulWidget {
  String? Search;
  Searchproducts({Key? key,required this.Search}) : super(key: key);
  @override
  _SearchproductsState createState() => _SearchproductsState();
}

class _SearchproductsState extends State<Searchproducts> {

  List<ProductModel> selectedProducts = [];
  bool isSelectionMode = false;
  Map<int, bool> sharingStatusMap = {};
  
  Future<List<ProductModel>> fetchBrandProduct() async {
    String url = baseUrl + "/searchproduct/"+widget.Search!;
    print("url ${url}");
    Uri uri = Uri.parse(url);
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<ProductModel> categories = [];
      for (var item in jsonData) {
        categories.add(ProductModel.fromJson(item));
      }
      return categories;
    } else {
      throw Exception('Failed to load Product');
    }
  }

  Future<void> _shareProcessedImages(List<ProductModel> selectedProducts, Map<int, bool> sharingStatusMap) async {
    setState(() {
      isLoading=true;
    });
    List<File> imagesToShare = [];
    for (int i = 0; i < selectedProducts.length; i++) {
      if(selectedProducts[i].Sizepricelist!=null)
      imagesToShare.add(await _addTextToImage(imagebaseUrl+selectedProducts[i].imgurl!,selectedProducts[i].design!+" "+selectedProducts[i].brand!,selectedProducts[i].Sizepricelist, sharingStatusMap[selectedProducts[i].id]));
    }

    // Share the processed images
    if (imagesToShare.isNotEmpty) {
     // Share.shareFiles(imagesToShare.map((image) => image.path).toList());
      await Share.shareXFiles(
        imagesToShare.map((image) => XFile(image.path)).toList(),
        text: 'Check out these images',
      );
    } else {
      // Handle the case when no images are marked for sharing
    }
    setState(() {
      isLoading=false;
    });
  }


  // Future<void> _shareImageWithText(String? imagePath, String text,List<Sizeprice>? Sizepricelist, bool? shareprice) async {
  //   final textImage = await _addTextToImage(imagePath!, text,Sizepricelist, shareprice! );
  //   Share.shareFiles([textImage.path]);
  // }

  Future<File> _addTextToImage(String imagePath, String text,List<Sizeprice>? Sizepricelist, bool? shareprice ) async {
    // Load the image from the network
    final ByteData imageData = await NetworkAssetBundle(Uri.parse(imagePath)).load('');
    final img.Image baseImage = img.decodeImage(imageData.buffer.asUint8List())!;
    final colore = img.ColorInt32.rgba(0, 0, 0, 100);
    // Draw text on the image
    final int fontSize = 40;
    final int padding = 16;
    int textHeight = fontSize + (padding * 2);
    final img.Image finalImage = img.copyResize(baseImage, width: baseImage.width, height: baseImage.height + textHeight);
    int textw=0;
    for (int i = 0; i < Sizepricelist!.length; i++) {
      print(textHeight);
      int j=i+1;
      Sizeprice sizePrice = Sizepricelist[i];
      int textH=textHeight*j;
      img.fillRect(finalImage, x1: 0, y1: finalImage.height - textH, x2: finalImage.width, y2: finalImage.height - textw, color: colore,alphaBlend: false,);
      // img.fillRect(finalImage, x1: 0, y1:finalImage.height - textH, x2:finalImage.width, y2:finalImage.height-textw, color: img.ColorInt32.rgba(0, 0, 0, 150));
      img.drawString(finalImage,text+" "+sizePrice.size!, font:img.arial48, x:padding, y:finalImage.height - textH + padding, );
      if(shareprice==true)
        img.drawString(finalImage,"Rs."+sizePrice.price!, font:img.arial48, x:finalImage.width-200, y:finalImage.height - textH + padding, );
      textw=textH;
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
    return
      Padding(
        padding: const EdgeInsets.all(5.0),
    child:
      Scaffold(
      appBar:AppBar(
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: SvgPicture.asset(
            backIcon,
            color: kDark,
          ),
        ),
        title: Text(
          isSelectionMode ? '${selectedProducts.length} selected' : 'All Products',
          style: TextStyle(
            color: kDark,
            fontSize: getTextSize(16),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (isSelectionMode)
            IconButton(
              icon: Icon(Icons.share,color: Colors.black,),
              onPressed: () {
                _showShareDialog(context);
              },
            ),
        ],
      ),
      body:isLoading? Center(child: CircularProgressIndicator()): FutureBuilder<List<ProductModel>>(
        future: fetchBrandProduct(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            List<ProductModel> categories = snapshot.data!;
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
               return ProductItem(
                  item: categories[index],
                 press: () {
                    print("selectProduct${selectedProducts.length}");
                   if (isSelectionMode) {
                     toggleSelection(categories[index]);
                   } else {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (builder) => ProductDetails(product: categories[index]),
                       ),
                     );
                     print("Category Clicked-${index}");
                   }
                 },
                 longpress: () {
                   setState(() {
                     toggleSelection(categories[index]);
                   });
                 },
                 isSelected: selectedProducts.any((product) => product.id == categories[index].id),
                );
              },
            );
          }
        },
      ),
    ),);
  }

  void toggleSelection(ProductModel product) {
    setState(() {
      final existingProductIndex = selectedProducts.indexWhere(
            (selectedProduct) => selectedProduct.id == product.id,
      );

      if (existingProductIndex != -1) {
        selectedProducts.removeAt(existingProductIndex);
      } else {
        selectedProducts.add(product);
      }

      isSelectionMode = selectedProducts.isNotEmpty;
    });
  }

  bool isLoading = false;
  void _showShareDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context)
    { return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
      return CupertinoAlertDialog(
        title: Text('Share Items'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total selected Items: ${selectedProducts.length}'),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Share price'),
                Text('Item Name'),
              ],
            ),
            Column(
              children: selectedProducts.map((product) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoSwitch(
                      value: sharingStatusMap[product.id!] ?? false,
                      // You can set the initial value based on selection
                      onChanged: (value) {
                        setState(() {
                          sharingStatusMap[product.id!] = value;
                        });
                      },
                    ),
                    SizedBox(width: 8), // Add some spacing
                    Text(product.design!+" "+product.brand!, style: GoogleFonts.aBeeZee(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: getTextSize(16),
                    ),),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context); // Close the dialog
            },
            child: Text('Cancel'),
          ),
          CupertinoDialogAction(
            onPressed: () {

              _shareProcessedImages(selectedProducts, sharingStatusMap);
              Navigator.pop(context); // Close the dialog
            },
            child: Text('Share'),
          ),
        ],
      );
    });
      },
    );
  }


}