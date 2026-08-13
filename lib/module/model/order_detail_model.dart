// ─── Sub-models ───────────────────────────────────────────────────────────────

class OrderItemDetail {
  final int id;
  final int? productId;
  final String? productName;
  final String? productCode;
  final String? slNo;
  final int qty;
  final double price;
  final double total;

  OrderItemDetail({
    required this.id,
    this.productId,
    this.productName,
    this.productCode,
    this.slNo,
    required this.qty,
    required this.price,
    required this.total,
  });

  factory OrderItemDetail.fromJson(Map<String, dynamic> j) => OrderItemDetail(
        id: j['id'] ?? 0,
        productId: j['product_id'],
        productName: j['product_name'],
        productCode: j['product_code'],
        slNo: j['sl_no'],
        qty: j['qty'] ?? 1,
        price: (j['price'] ?? 0).toDouble(),
        total: (j['total'] ?? j['price'] ?? 0).toDouble(),
      );
}

class ExchangeItemDetail {
  final int id;
  final int? exProductId;
  final String? productName;
  final int qty;
  final double price;
  final double total;

  ExchangeItemDetail({
    required this.id,
    this.exProductId,
    this.productName,
    required this.qty,
    required this.price,
    required this.total,
  });

  factory ExchangeItemDetail.fromJson(Map<String, dynamic> j) =>
      ExchangeItemDetail(
        id: j['id'] ?? 0,
        exProductId: j['ex_product_id'],
        productName: j['name'],
        qty: j['qty'] ?? 1,
        price: (j['price'] ?? 0).toDouble(),
        total: (j['total'] ?? 0).toDouble(),
      );
}

class PaymentDetail {
  final int id;
  final String? modeName;
  final double amount;
  final String? details;

  PaymentDetail({
    required this.id,
    this.modeName,
    required this.amount,
    this.details,
  });

  factory PaymentDetail.fromJson(Map<String, dynamic> j) => PaymentDetail(
        id: j['id'] ?? 0,
        modeName: j['mode_name'] ?? j['payment_mode'],
        amount: (j['amount'] ?? 0).toDouble(),
        details: j['payment_details'] ?? j['details'],
      );
}

class DeliverySlotDetail {
  final int? slotId;
  final String? slotLabel;
  final String? deliveryDate;

  DeliverySlotDetail({this.slotId, this.slotLabel, this.deliveryDate});

  factory DeliverySlotDetail.fromJson(Map<String, dynamic> j) =>
      DeliverySlotDetail(
        slotId: j['slot_id'] == null ? null : int.tryParse(j['slot_id'].toString()),
        slotLabel: j['slot_label'],
        deliveryDate: j['delivery_date'],
      );
}

// ─── Main detail model ────────────────────────────────────────────────────────

class OrderDetailModel {
  // Order info
  final int id;
  final String? orderNo;
  final String? orderRef;
  final String? orderDate;
  final int company;
  final String companyName;
  final String? billingStatus;
  final bool isExchange;
  final String? deliveryDate;
  final String? deliveryInst;
  final String? notes;
  final String? createdBy;
  final String? createdAt;

  // Customer
  final int customerId;
  final String? customerName;
  final String? customerPhone;
  final String? customerPhone2;

  // Addresses
  final String? billingAdd;
  final String? shippingAdd;
  final String? installationAdd;

  // Financials
  final double subTotalBeforeExchange;
  final double exchangeSubtotal;
  final double subTotalAfterExchange;
  final double discount;
  final double grandTotal;
  final double totalPaid;
  final double balanceDue;

  // Staff
  final String? finalStaffName;
  final String? installationStaffName;

  // Line items
  final List<OrderItemDetail> items;
  final List<ExchangeItemDetail> exchangeItems;
  final List<PaymentDetail> payments;
  final List<DeliverySlotDetail> deliverySlots;

  final String? orderPdfLink;
  final String? deliverySlipLink;

  OrderDetailModel({
    required this.id,
    this.orderNo,
    this.orderRef,
    this.orderDate,
    required this.company,
    required this.companyName,
    this.billingStatus,
    required this.isExchange,
    this.deliveryDate,
    this.deliveryInst,
    this.notes,
    this.createdBy,
    this.createdAt,
    required this.customerId,
    this.customerName,
    this.customerPhone,
    this.customerPhone2,
    this.billingAdd,
    this.shippingAdd,
    this.installationAdd,
    required this.subTotalBeforeExchange,
    required this.exchangeSubtotal,
    required this.subTotalAfterExchange,
    required this.discount,
    required this.grandTotal,
    required this.totalPaid,
    required this.balanceDue,
    this.finalStaffName,
    this.installationStaffName,
    required this.items,
    required this.exchangeItems,
    required this.payments,
    required this.deliverySlots,
    required this.orderPdfLink,
    required this.deliverySlipLink,
  });

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;

    // Safe int parser — handles both "5" and 5
    int parseInt(dynamic v, [int fallback = 0]) {
      if (v == null) return fallback;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString()) ?? fallback;
    }

    List<OrderItemDetail> parseItems(dynamic raw) =>
        (raw as List? ?? []).map((e) => OrderItemDetail.fromJson(e)).toList();

    List<ExchangeItemDetail> parseEx(dynamic raw) =>
        (raw as List? ?? []).map((e) => ExchangeItemDetail.fromJson(e)).toList();

    List<PaymentDetail> parsePay(dynamic raw) =>
        (raw as List? ?? []).map((e) => PaymentDetail.fromJson(e)).toList();

    List<DeliverySlotDetail> parseSlots(dynamic raw) =>
        (raw as List? ?? []).map((e) => DeliverySlotDetail.fromJson(e)).toList();

    final grandTotal = (data['g_total'] ?? data['grand_total'] ?? 0).toDouble();
    final totalPaid  = (data['total_paid'] ?? 0).toDouble();

    return OrderDetailModel(
      id:          parseInt(data['id']),
      orderNo:     data['order_no']?.toString(),
      orderRef:    data['order_ref']?.toString(),
      orderDate:   data['order_date'],
      company:     parseInt(data['company'], 1),
      companyName: data['company_name'] ?? '',
      billingStatus:    data['billing_status'],
      isExchange:       data['is_exchange'] == true || data['is_exchange'] == 1,
      deliveryDate:     data['delivery_date'],
      deliveryInst:     data['delivery_inst'],
      notes:            data['notes'],
      createdBy:        data['created_by'],
      createdAt:        data['created_at'],
      customerId:       parseInt(data['customer_id'] ?? data['customer']?['id']),
      customerName:     data['customer_name'] ?? data['customer']?['name'],
      customerPhone:    data['customer_phone'] ?? data['customer']?['phone'],
      customerPhone2:   data['customer_phone2'] ?? data['customer']?['phone2'],
      billingAdd:       data['billing_add'],
      shippingAdd:      data['shipping_add'],
      installationAdd:  data['installation_add'],
      subTotalBeforeExchange: (data['sub_total_b_ex']    ?? 0).toDouble(),
      exchangeSubtotal:       (data['exchangesubtotal']  ?? 0).toDouble(),
      subTotalAfterExchange:  (data['sub_total_a_ex']    ?? 0).toDouble(),
      discount:               (data['discount']          ?? 0).toDouble(),
      grandTotal:   grandTotal,
      totalPaid:    totalPaid,
      balanceDue:   (data['balance_due'] ?? grandTotal - totalPaid).toDouble(),
      finalStaffName:       data['final_staff_name'] ?? data['order_final_staff_name'],
      installationStaffName: data['installation_staff_name'],
      items:         parseItems(data['items']),
      exchangeItems: parseEx(data['exchange_items']),
      payments:      parsePay(data['payments']),
      deliverySlots: parseSlots(data['delivery_slots'] ?? data['delivery_schedules']),
      orderPdfLink: data['order_pdf_link'] as String?,
      deliverySlipLink: data['delivery_slip_link'] as String?,
    );
  }
}

class StaffPickOption {
  final int id;
  final String name;
  final String? phone;
  final String? department;

  StaffPickOption({required this.id, required this.name, this.phone, this.department});

  factory StaffPickOption.fromJson(Map<String, dynamic> j) => StaffPickOption(
    id: j['id'] ?? 0,
    name: j['name'] ?? '',
    phone: j['phone'],
    department: j['department'],
  );

  String get displayLabel =>
      '$name${department != null && department!.isNotEmpty ? " ($department" : ""}${phone != null ? " - $phone)" : (department != null && department!.isNotEmpty ? ")" : "")}';
}
