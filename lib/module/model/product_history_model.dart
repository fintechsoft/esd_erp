class OrderHistoryItem {
  final int orderId;
  final String? billingDetails;
  final String? orderDate;
  final String? company;
  final int? customerId;
  final double? gTotal;
  final int? qty;
  final double? price;
  final String? slNo;
  final String? customerName;
  final String? customerPhone;
  final String? customerPhone2;
  final List<OrderLineItem> items;

  const OrderHistoryItem({
    required this.orderId,
    this.billingDetails,
    this.orderDate,
    this.company,
    this.customerId,
    this.gTotal,
    this.qty,
    this.price,
    this.slNo,
    this.customerName,
    this.customerPhone,
    this.customerPhone2,
    this.items = const [],
  });

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return OrderHistoryItem(
      orderId: int.tryParse(json['order_id'].toString()) ?? 0,
      billingDetails: json['billing_details'],
      orderDate: json['order_date'],
      company: json['company'],
      customerId: int.tryParse(json['customer_id']?.toString() ?? ''),
      gTotal: double.tryParse(json['g_total']?.toString() ?? ''),
      qty: int.tryParse(json['qty']?.toString() ?? ''),
      price: double.tryParse(json['price']?.toString() ?? ''),
      slNo: json['sl_no'],
      customerName: json['customer_name'],
      customerPhone: json['customer_phone'],
      customerPhone2: json['customer_phone2'],
      items: rawItems.map((e) => OrderLineItem.fromJson(e)).toList(),
    );
  }
}

class OrderLineItem {
  final int id;
  final int? orderId;
  final int? productId;
  final int? qty;
  final double? price;
  final String? slNo;
  final String? productName;
  final String? productCode;

  const OrderLineItem({
    required this.id,
    this.orderId,
    this.productId,
    this.qty,
    this.price,
    this.slNo,
    this.productName,
    this.productCode,
  });

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      id: int.tryParse(json['id'].toString()) ?? 0,
      orderId: int.tryParse(json['order_id']?.toString() ?? ''),
      productId: int.tryParse(json['product_id']?.toString() ?? ''),
      qty: int.tryParse(json['qty']?.toString() ?? ''),
      price: double.tryParse(json['price']?.toString() ?? ''),
      slNo: json['sl_no'],
      productName: json['product_name'],
      productCode: json['product_code'],
    );
  }
}

class PurchaseHistoryItem {
  final int purchaseId;
  final String? purchaseRefNo;
  final String? purchaseDate;
  final int? vendorId;
  final String? vendorName;
  final String? warehouse;
  final int? qty;
  final double? price;

  const PurchaseHistoryItem({
    required this.purchaseId,
    this.purchaseRefNo,
    this.purchaseDate,
    this.vendorId,
    this.vendorName,
    this.warehouse,
    this.qty,
    this.price,
  });

  factory PurchaseHistoryItem.fromJson(Map<String, dynamic> json) {
    return PurchaseHistoryItem(
      purchaseId: int.tryParse(json['purchase_id'].toString()) ?? 0,
      purchaseRefNo: json['purchase_ref_no'],
      purchaseDate: json['purchase_date'],
      vendorId: int.tryParse(json['vendor_id']?.toString() ?? ''),
      vendorName: json['vendor_name'],
      warehouse: json['warehouse'],
      qty: int.tryParse(json['qty']?.toString() ?? ''),
      price: double.tryParse(json['price']?.toString() ?? ''),
    );
  }
}
