// ── Form reference data loaded from GET api/v1/orders/form-data/{company} ────

// class CustomerOption {
//   final int id;
//   final String name;
//   final String phone;
//   final String? phone2;
//   final String? email;
//
//   CustomerOption(
//       {required this.id,
//       required this.name,
//       required this.phone,
//       this.phone2,
//       this.email});
//
//   factory CustomerOption.fromJson(Map<String, dynamic> j) => CustomerOption(
//         id: j['id'] ?? 0,
//         name: j['name'] ?? '',
//         phone: j['phone'] ?? '',
//         phone2: j['phone2'],
//         email: j['email'],
//       );
//
//   String get displayLabel => '$phone (${name})';
// }
//
// class AddressOption {
//   final int id;
//   final String addressType;
//   final String fullAddress;
//
//   AddressOption(
//       {required this.id,
//       required this.addressType,
//       required this.fullAddress});
//
//   factory AddressOption.fromJson(Map<String, dynamic> j) => AddressOption(
//         id: j['id'] ?? 0,
//         addressType: j['address_type'] ?? '',
//         fullAddress: j['full_address'] ?? j['address'] ?? '',
//       );
// }

// ─── CustomerOption — updated with address field ──────────────────────────────
// Place in: lib/module/model/add_order_form_model.dart (replace existing class)
// or in its own file: lib/module/model/customer_model.dart

import 'package:flutter/foundation.dart';

class CustomerOption {
  final int id;
  final String name;
  final String phone;
  final String? phone2;
  final String? email;
  final String? address;

  CustomerOption({
    required this.id,
    required this.name,
    required this.phone,
    this.phone2,
    this.email,
    this.address,
  });

  factory CustomerOption.fromJson(Map<String, dynamic> j) => CustomerOption(
    id: j['id'] ?? 0,
    name: j['name'] ?? '',
    phone: j['phone'] ?? '',
    phone2: j['phone2'],
    email: j['email'],
    address: j['address'],
  );

  String get displayLabel => '$phone ($name)';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'phone2': phone2 ?? '',
    'email': email ?? '',
    'address': address ?? '',
  };
}

// ─── AddressOption — unchanged ────────────────────────────────────────────────

class AddressOption {
  final int id;
  final String addressType;
  final String fullAddress;

  AddressOption({
    required this.id,
    required this.addressType,
    required this.fullAddress,
  });

  factory AddressOption.fromJson(Map<String, dynamic> j) => AddressOption(
    id: j['id'] ?? 0,
    addressType: j['address_type'] ?? '',
    fullAddress: j['full_address'] ?? j['address'] ?? '',
  );
}

// ─── CustomerOrderSummary — order history row ─────────────────────────────────

class CustomerOrderSummary {
  final int id;
  final String? orderNo;
  final String? orderDate;
  final String? deliveryDate;
  final int company;
  final String companyName;
  final double grandTotal;
  final double totalPaid;
  final double balanceDue;
  final String? billingStatus;
  final bool isExchange;
  final int itemCount;
  final String? createdAt;

  CustomerOrderSummary({
    required this.id,
    this.orderNo,
    this.orderDate,
    this.deliveryDate,
    required this.company,
    required this.companyName,
    required this.grandTotal,
    required this.totalPaid,
    required this.balanceDue,
    this.billingStatus,
    required this.isExchange,
    required this.itemCount,
    this.createdAt,
  });

  factory CustomerOrderSummary.fromJson(Map<String, dynamic> j) =>
      CustomerOrderSummary(
        id: j['id'] ?? 0,
        orderNo: j['order_no']?.toString(),
        orderDate: j['order_date'],
        deliveryDate: j['delivery_date'],
        company: j['company'] ?? 1,
        companyName: j['company_name'] ?? '',
        grandTotal: (j['grand_total'] ?? 0).toDouble(),
        totalPaid: (j['total_paid'] ?? 0).toDouble(),
        balanceDue: (j['balance_due'] ?? 0).toDouble(),
        billingStatus: j['billing_status'],
        isExchange: j['is_exchange'] == true || j['is_exchange'] == 1,
        itemCount: j['item_count'] ?? 0,
        createdAt: j['created_at'],
      );
}

// ─── CustomerStats ────────────────────────────────────────────────────────────

class CustomerStats {
  final int totalOrders;
  final double totalSpend;
  final double totalBalance;

  CustomerStats({
    required this.totalOrders,
    required this.totalSpend,
    required this.totalBalance,
  });

  factory CustomerStats.fromJson(Map<String, dynamic> j) => CustomerStats(
    totalOrders: j['total_orders'] ?? 0,
    totalSpend: (j['total_spend'] ?? 0).toDouble(),
    totalBalance: (j['total_balance'] ?? 0).toDouble(),
  );
}

// ─── CustomerDetail — full detail response ────────────────────────────────────

class CustomerDetail {
  final CustomerOption customer;
  final CustomerStats stats;
  final List<CustomerOrderSummary> orders;
  final Map<String, List<AddressOption>> addresses;

  CustomerDetail({
    required this.customer,
    required this.stats,
    required this.orders,
    required this.addresses,
  });

  factory CustomerDetail.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;

    final rawAddresses = data['addresses'] ?? {};
    final Map<String, List<AddressOption>> addressMap = {};
    for (final key in ['billing', 'delivery', 'installation']) {
      addressMap[key] = (rawAddresses[key] as List? ?? [])
          .map((e) => AddressOption.fromJson(e))
          .toList();
    }

    return CustomerDetail(
      customer: CustomerOption.fromJson(data['customer'] ?? {}),
      stats: CustomerStats.fromJson(data['stats'] ?? {}),
      orders: (data['orders'] as List? ?? [])
          .map((e) => CustomerOrderSummary.fromJson(e))
          .toList(),
      addresses: addressMap,
    );
  }
}

class ProductInvOption {
  final int id;
  final int productId;
  final String productName;
  final String? productCode;
  final String? slNo;

  ProductInvOption(
      {required this.id,
      required this.productId,
      required this.productName,
      this.productCode,
      this.slNo});

  factory ProductInvOption.fromJson(Map<String, dynamic> j) => ProductInvOption(
    id: j['inv_id'] ?? j['id'] ?? 0,   // ← read inv_id first
    productId: j['product_id'] ?? 0,
    productName: j['product_name'] ?? '',
    productCode: j['product_code'],
    slNo: j['sl_no'],
  );

  String get displayLabel =>
      '${productName}${productCode != null ? " → $productCode" : ""}${slNo != null ? " - $slNo" : ""}';
}

class ExchangeProductOption {
  final int id;
  final String name;

  ExchangeProductOption({required this.id, required this.name});

  factory ExchangeProductOption.fromJson(Map<String, dynamic> j) =>
      ExchangeProductOption(id: j['id'] ?? 0, name: j['name'] ?? '');
}

class PaymentModeOption {
  final int id;
  final String name;

  PaymentModeOption({required this.id, required this.name});

  factory PaymentModeOption.fromJson(Map<String, dynamic> j) =>
      PaymentModeOption(id: j['id'] ?? 0, name: j['name'] ?? '');
}

class StaffOption {
  final int id;
  final String name;
  final String? department;
  final String? phone;

  StaffOption(
      {required this.id, required this.name, this.department, this.phone});

  factory StaffOption.fromJson(Map<String, dynamic> j) => StaffOption(
        id: j['id'] ?? 0,
        name: j['name'] ?? '',
        department: j['department'],
        phone: j['phone'],
      );

  String get displayLabel =>
      '$name${department != null ? " ($department" : ""}${phone != null ? " - $phone)" : (department != null ? ")" : "")}';
}

class DeliverySlotOption {
  final int id;
  final String label;

  DeliverySlotOption({
    required this.id,
    required this.label,
  });

  factory DeliverySlotOption.fromJson(Map<String, dynamic> j) {
    return DeliverySlotOption(
      id: int.tryParse(j['id'].toString()) ?? 0,
      label: j['slot_label']?.toString() ?? '',
    );
  }
}

// ── Form data container ───────────────────────────────────────────────────────

class OrderFormData {
  final int nextOrderNo;
  final List<CustomerOption> customers;
  final List<ProductInvOption> inventory;
  final List<ExchangeProductOption> exchangeProducts;
  final List<PaymentModeOption> paymentModes;
  final List<StaffOption> staff;

  OrderFormData({
    required this.nextOrderNo,
    required this.customers,
    required this.inventory,
    required this.exchangeProducts,
    required this.paymentModes,
    required this.staff,
  });

  factory OrderFormData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return OrderFormData(
      nextOrderNo: data['next_order_no'] ?? data['order_no'] ?? 1,
      customers: (data['customers'] as List? ?? [])
          .map((e) => CustomerOption.fromJson(e))
          .toList(),
      inventory: (data['inventory'] as List? ?? [])
          .map((e) => ProductInvOption.fromJson(e))
          .toList(),
      exchangeProducts: (data['exchange_products'] as List? ?? [])
          .map((e) => ExchangeProductOption.fromJson(e))
          .toList(),
      paymentModes: (data['payment_modes'] as List? ?? [])
          .map((e) => PaymentModeOption.fromJson(e))
          .toList(),
      staff: (data['staff'] as List? ?? [])
          .map((e) => StaffOption.fromJson(e))
          .toList(),
    );
  }
}

// ── Local form line-item models (used only inside AddOrderController) ─────────

class OrderItemEntry {
  final String id = UniqueKey().toString();
  ProductInvOption? product;
  double price;
  OrderItemEntry({this.product, this.price = 0});
}

class ExchangeItemEntry {
  final String id = UniqueKey().toString(); // ← stable identity
  ExchangeProductOption? product;
  int qty;
  double price;
  ExchangeItemEntry({this.product, this.qty = 1, this.price = 0});
}

class PaymentEntry {
  final String id = UniqueKey().toString(); // ← stable identity
  PaymentModeOption? mode;
  double amount;
  String details;
  PaymentEntry({this.mode, this.amount = 0, this.details = ''});
}

// ── Single address entry ──────────────────────────────────────────────────────

class CustomerAddress {
  final int    id;
  final String addressType;
  final String fullAddress;

  CustomerAddress({
    required this.id,
    required this.addressType,
    required this.fullAddress,
  });

  factory CustomerAddress.fromJson(Map<String, dynamic> j) => CustomerAddress(
    id:          j['id']           as int? ?? 0,
    addressType: j['address_type'] as String? ?? '',
    fullAddress: j['full_address'] as String? ??
        j['address']      as String? ?? '',
  );
}

// ── Grouped addresses (billing / delivery / installation) ─────────────────────

class CustomerAddresses {
  final List<CustomerAddress> billing;
  final List<CustomerAddress> delivery;
  final List<CustomerAddress> installation;

  CustomerAddresses({
    required this.billing,
    required this.delivery,
    required this.installation,
  });

  factory CustomerAddresses.fromJson(Map<String, dynamic> j) =>
      CustomerAddresses(
        billing: (j['billing'] as List? ?? [])
            .map((e) => CustomerAddress.fromJson(e))
            .toList(),
        delivery: (j['delivery'] as List? ?? [])
            .map((e) => CustomerAddress.fromJson(e))
            .toList(),
        installation: (j['installation'] as List? ?? [])
            .map((e) => CustomerAddress.fromJson(e))
            .toList(),
      );

  // Convenience — true if no addresses exist at all
  bool get isEmpty =>
      billing.isEmpty && delivery.isEmpty && installation.isEmpty;
}