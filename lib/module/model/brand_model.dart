import 'package:esderp/module/model/product_model.dart';

class BrandModel {
  BrandModel({
    this.id,
    this.name,
    this.img,
    this.createdAt,
    this.updatedAt,});

  BrandModel.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    img = json['img'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
     }

  String? id;
  String? name;
  String? img;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['img'] = img;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
