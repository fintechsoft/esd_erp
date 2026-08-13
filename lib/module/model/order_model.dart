import 'package:esderp/module/model/order_detail_model.dart';

import 'delivery_dispatch_model.dart';

class OrderModel {
  final int id;
  final String? orderNo;
  final String? orderDate;
  final String? deliveryDate;
  final int company;
  final String companyName;
  final int customerId;
  final String? customerName;
  final String? customerPhone;
  final double grandTotal;
  final double totalPaid;
  final double balanceDue;
  final String? billingStatus;
  final bool isExchange;
  final int itemCount;
  final String? createdBy;
  final String? createdAt;

  final String? orderPdfLink;
  final String? deliverySlipLink;

  final List<DeliveryDispatch> deliveryDispatch;
  final List<DeliverySlotDetail> deliverySlots;

  OrderModel({
    required this.id,
    this.orderNo,
    this.orderDate,
    this.deliveryDate,
    required this.company,
    required this.companyName,
    required this.customerId,
    this.customerName,
    this.customerPhone,
    required this.grandTotal,
    required this.totalPaid,
    required this.balanceDue,
    this.billingStatus,
    required this.isExchange,
    required this.itemCount,
    this.createdBy,
    this.createdAt,
    required this.orderPdfLink,
    required this.deliverySlipLink,
    this.deliveryDispatch = const [],
    required this.deliverySlots,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? 0,
      orderNo: json['order_no']?.toString(),
      orderDate: json['order_date'],
      deliveryDate: json['delivery_date'],
      company: json['company'] ?? 1,
      companyName: json['company_name'] ?? '',
      customerId: json['customer_id'] ?? 0,
      customerName: json['customer_name'],
      customerPhone: json['customer_phone'],
      grandTotal: (json['grand_total'] ?? 0).toDouble(),
      totalPaid: (json['total_paid'] ?? 0).toDouble(),
      balanceDue: (json['balance_due'] ?? 0).toDouble(),
      billingStatus: json['billing_status'],
      isExchange: json['is_exchange'] ?? false,
      itemCount: json['item_count'] ?? 0,
      createdBy: json['created_by'],
      createdAt: json['created_at'],
      orderPdfLink: json['order_pdf_link'] as String?,
      deliverySlipLink: json['delivery_slip_link'] as String?,
      deliveryDispatch: (json['delivery_dispatch'] as List? ?? [])
          .map((d) => DeliveryDispatch.fromJson(d))
          .toList(),
      deliverySlots: (json['deliverySchedules'] as List? ?? [])
          .map((d) => DeliverySlotDetail.fromJson(d))
          .toList(),
    );
  }

  // ── Convenience getters ────────────────────────────────────────────────
  bool get hasDispatchItems => deliveryDispatch.isNotEmpty;

  bool get allDispatched =>
      hasDispatchItems && deliveryDispatch.every((d) => d.isDispatched);

  bool get allDelivered =>
      hasDispatchItems && deliveryDispatch.every((d) => d.isDelivered);

  bool get partiallyDispatched =>
      hasDispatchItems &&
          deliveryDispatch.any((d) => d.isDispatched) &&
          !allDispatched;

  bool get partiallyDelivered =>
      hasDispatchItems &&
          deliveryDispatch.any((d) => d.isDelivered) &&
          !allDelivered;
}

class OrderPaginationModel {
  final List<OrderModel> orders;
  final int total;
  final int page;
  final int perPage;
  final int pages;

  OrderPaginationModel({
    required this.orders,
    required this.total,
    required this.page,
    required this.perPage,
    required this.pages,
  });

  factory OrderPaginationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final pagination = data['pagination'] ?? {};
    final orderList = (data['orders'] as List? ?? [])
        .map((o) => OrderModel.fromJson(o))
        .toList();
    return OrderPaginationModel(
      orders: orderList,
      total: pagination['total'] ?? 0,
      page: pagination['page'] ?? 1,
      perPage: pagination['per_page'] ?? 20,
      pages: pagination['pages'] ?? 1,
    );
  }
}