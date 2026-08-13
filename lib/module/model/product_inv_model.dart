class ProductInvItem {
  final int id;
  final int productId;
  final String? slNo;
  final String? qrCode;
  final int? warehouse;
  final String? warehouseName;
  final int issued;
  final int disposed;
  final int? isValidate;
  final int? isDisplayed;
  final int? isDefective;
  final int? isSnError;

  // From purchase join
  final String? purchaseDate;
  final String? refNo;
  final String? vendorName;

  // From order join
  final int? orderId;
  final String? orderDate;
  final String? billNo;
  final int? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? customerPhone2;

  const ProductInvItem({
    required this.id,
    required this.productId,
    this.slNo,
    this.qrCode,
    this.warehouse,
    this.warehouseName,
    required this.issued,
    required this.disposed,
    this.isValidate,
    this.isDisplayed,
    this.isDefective,
    this.isSnError,
    this.purchaseDate,
    this.refNo,
    this.vendorName,
    this.orderId,
    this.orderDate,
    this.billNo,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.customerPhone2,
  });

  factory ProductInvItem.fromJson(Map<String, dynamic> json) {
    return ProductInvItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      slNo: json['sl_no']?.toString(),
      qrCode: json['qr_code'],
      warehouse: int.tryParse(json['warehouse']?.toString() ?? ''),
      warehouseName: json['warehouse_name'],
      issued: int.tryParse(json['issued']?.toString() ?? '0') ?? 0,
      disposed: int.tryParse(json['disposed']?.toString() ?? '0') ?? 0,
      isValidate: int.tryParse(json['is_validate']?.toString() ?? ''),
      isDisplayed: int.tryParse(json['is_displayed']?.toString() ?? ''),
      isDefective: int.tryParse(json['is_defective']?.toString() ?? ''),
      isSnError: int.tryParse(json['is_sn_error']?.toString() ?? ''),
      purchaseDate: json['purchase_date'],
      refNo: json['ref_no'],
      vendorName: json['vendor_name'],
      orderId: int.tryParse(json['order_id']?.toString() ?? ''),
      orderDate: json['order_date'],
      billNo: json['bill_no'],
      customerId: int.tryParse(json['customer_id']?.toString() ?? ''),
      customerName: json['customer_name'],
      customerPhone: json['customer_phone'],
      customerPhone2: json['customer_phone2'],
    );
  }

  String get stockStatus {
    if (disposed == 1) return 'Disposed';
    if (issued == 1) return 'Issued';
    return 'In Stock';
  }
}
