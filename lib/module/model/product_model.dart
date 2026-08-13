class ProductModel {
  ProductModel({
    this.id,
    this.title,
    this.imgurl,
    this.brand,
    this.category,
    this.design,
    this.color,
    this.createdAt,
    this.updatedAt,
    this.Sizepricelist,
  });

  ProductModel.fromJson(dynamic json) {
    id = int.parse(json['id']);
    title = json['name'];
    imgurl = json['img'];
    brand = json['brand'];
    category = json['category'];
    design = json['design'];
    color = json['color'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['Sizeprice'] != null) {
      Sizepricelist = [];
      json['Sizeprice'].forEach((v) {
        Sizepricelist?.add(Sizeprice.fromJson(v));
      });
    }

  }
  int? id;
  String? title;
  String? imgurl;
  String? brand;
  String? category;
  String? design;
  String? color;
  String? createdAt;
  String? updatedAt;
  List<Sizeprice>? Sizepricelist;


  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['title'] = title;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    if (Sizeprice != null) {
      map['Sizeprice'] = Sizepricelist?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Sizeprice {
  Sizeprice({
    this.id,
    this.itemid,
    this.size,
    this.price,
    this.createdAt,
    this.updatedAt,

  });

  Sizeprice.fromJson(dynamic json) {
    id = int.parse(json['id']);
    itemid = json['itemid'];
    size = json['size'];
    price = json['price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  int? id;
  String? itemid;
  String? size;
  String? price;
  String? createdAt;
  String? updatedAt;


  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['itemid'] = itemid;
    map['size'] = size;
    map['price'] = price;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }
}

class Category {
  Category({
    this.id,
    this.name,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.locale,
  });

  Category.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    publishedAt = json['published_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    locale = json['locale'];
  }
  int? id;
  String? name;
  String? publishedAt;
  String? createdAt;
  String? updatedAt;
  String? locale;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['published_at'] = publishedAt;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['locale'] = locale;
    return map;
  }
}
