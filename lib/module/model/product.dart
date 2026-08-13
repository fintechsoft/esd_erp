class Product {
  final int id;
  final String name;
  final String code;
  final double? cost;
  final int? alertQty;
  final int? brand;
  final String? brandName;
  final int? category;
  final String? categoryName;
  final int? subcategory;
  final String? subcategoryName;
  final String? unit;
  final String? color;
  final String? warranty;
  final String? details;
  final String? img;
  final int? inStock;

  const Product({
    required this.id,
    required this.name,
    required this.code,
    this.cost,
    this.alertQty,
    this.brand,
    this.brandName,
    this.category,
    this.categoryName,
    this.subcategory,
    this.subcategoryName,
    this.unit,
    this.color,
    this.warranty,
    this.details,
    this.img,
    this.inStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      cost: double.tryParse(json['cost']?.toString() ?? ''),
      alertQty: int.tryParse(json['alert_qty']?.toString() ?? ''),
      brand: int.tryParse(json['brand']?.toString() ?? ''),
      brandName: json['brand_name'],
      category: int.tryParse(json['category']?.toString() ?? ''),
      categoryName: json['category_name'],
      subcategory: int.tryParse(json['subcategory']?.toString() ?? ''),
      subcategoryName: json['subcategory_name'],
      unit: json['unit']?.toString(),
      color: json['color'],
      warranty: json['warranty'],
      details: json['details'],
      img: json['img'],
      inStock: int.tryParse(json['in_stock']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'cost': cost,
    'alert_qty': alertQty,
    'brand': brand,
    'brand_name': brandName,
    'category': category,
    'category_name': categoryName,
    'subcategory': subcategory,
    'subcategory_name': subcategoryName,
    'unit': unit,
    'color': color,
    'warranty': warranty,
    'details': details,
    'img': img,
    'in_stock': inStock,
  };
}