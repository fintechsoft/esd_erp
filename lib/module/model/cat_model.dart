import 'package:esderp/module/model/product_model.dart';

class CatModel {
  CatModel({
    this.id,
    this.name,
    this.createdAt,
    this.updatedAt,});

  CatModel.fromJson(dynamic json) {
    id = int.parse(json['id']);
    name = json['name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  int? id;
  String? name;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
