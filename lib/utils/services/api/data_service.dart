import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:esderp/constants/api_path.dart';
import 'package:esderp/module/model/brand_model.dart';
import 'package:esderp/module/model/cat_model.dart';
import 'package:esderp/module/model/product_model.dart';
import 'package:esderp/utils/helper/exception.dart';

class DataService {
  DataService._();
  static final DataService _instance = DataService._();
  static DataService get instance => _instance;

  // Future<Map<String, dynamic>> getBrandProduct(String brand) async {
  //   String url = baseUrl + "/brandproduct/"+brand;
  //   print("url ${url}");
  //   Uri uri = Uri.parse(url);
  //   try {
  //     http.Response response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final responseData = jsonDecode(response.body);
  //       final _list = <ProductModel>[];
  //       responseData.forEach((e) {
  //         _list.add(ProductModel.fromJson(e));
  //       });
  //       final map = {"code": response.statusCode, "data": _list};
  //       return map;
  //     } else {
  //       final map = {"code": response.statusCode, "data": response.body};
  //       return map;
  //     }
  //   } on SocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     rethrow;
  //   }
  // }
  //
  // Future<Map<String, dynamic>> getCategoryProduct(String category) async {
  //   String url = baseUrl + "/categoryproduct/"+category;
  //   print("url ${url}");
  //   Uri uri = Uri.parse(url);
  //   try {
  //     http.Response response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final responseData = jsonDecode(response.body);
  //       final _list = <ProductModel>[];
  //       responseData.forEach((e) {
  //         _list.add(ProductModel.fromJson(e));
  //       });
  //       final map = {"code": response.statusCode, "data": _list};
  //       return map;
  //     } else {
  //       final map = {"code": response.statusCode, "data": response.body};
  //       return map;
  //     }
  //   } on SocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     rethrow;
  //   }
  // }
  //
  // Future<Map<String, dynamic>> getAllProduct() async {
  //   String url = baseUrl + productUrl;
  //   Uri uri = Uri.parse(url);
  //   try {
  //     http.Response response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final responseData = jsonDecode(response.body);
  //       // ignore: avoid_print
  //       // print(responseData);
  //       final _list = <ProductModel>[];
  //       responseData.forEach((e) {
  //         _list.add(ProductModel.fromJson(e));
  //       });
  //
  //       final map = {"code": response.statusCode, "data": _list};
  //       return map;
  //     } else {
  //       final map = {"code": response.statusCode, "data": response.body};
  //       return map;
  //     }
  //   } on SocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     rethrow;
  //   }
  // }
  //
  // Future<Map<String, dynamic>> getCategory() async {
  //   String url = baseUrl + categoryUrl;
  //   Uri uri = Uri.parse(url);
  //   try {
  //     http.Response response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final responseData = jsonDecode(response.body);
  //       // ignore: avoid_print
  //       // print(responseData);
  //       final _list = <CatModel>[];
  //       responseData.forEach((e) {
  //         _list.add(CatModel.fromJson(e));
  //       });
  //
  //       final map = {"code": response.statusCode, "data": _list};
  //       return map;
  //     } else {
  //       final map = {"code": response.statusCode, "data": response.body};
  //       return map;
  //     }
  //   } on SocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     rethrow;
  //   }
  // }
  //
  // Future<Map<String, dynamic>> getBrands() async {
  //   String url = baseUrl + brandUrl;
  //   Uri uri = Uri.parse(url);
  //   try {
  //     http.Response response = await http.get(uri);
  //     if (response.statusCode == 200) {
  //       final responseData = jsonDecode(response.body);
  //       final _list = <BrandModel>[];
  //       responseData.forEach((e) {
  //         _list.add(BrandModel.fromJson(e));
  //       });
  //       final map = {"code": response.statusCode, "data": _list};
  //       return map;
  //     } else {
  //       final map = {"code": response.statusCode, "data": response.body};
  //       return map;
  //     }
  //   } on SocketException {
  //     throw FetchDataException('No Internet connection', uri.toString());
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     rethrow;
  //   }
  // }

}
