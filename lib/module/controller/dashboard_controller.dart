import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../constants/api_path.dart';

// ── Recent order model (lightweight, for dashboard only) ──────────────────────
class DashboardOrder {
  final int orderId;
  final String? customerName;
  final String? customerPhone;
  final double? grandTotal;
  final String? orderDate;
  final String? status;          // map from your order fields
  final String? billingDetails;  // bill / sl_no

  const DashboardOrder({
    required this.orderId,
    this.customerName,
    this.customerPhone,
    this.grandTotal,
    this.orderDate,
    this.status,
    this.billingDetails,
  });

  factory DashboardOrder.fromJson(Map<String, dynamic> j) {
    // Derive a display status from whatever flags your API returns
    String status = 'New';
    if (j['status'] != null) {
      final s = j['status'].toString().toLowerCase();
      if (s.contains('ready') || s.contains('complete') || s == '2') status = 'Ready';
      else if (s.contains('pending') || s == '1') status = 'Pending';
    }
    return DashboardOrder(
      orderId: int.tryParse(j['order_id']?.toString() ?? j['id']?.toString() ?? '0') ?? 0,
      customerName: j['customer_name'],
      customerPhone: j['customer_phone'],
      grandTotal: double.tryParse(j['g_total']?.toString() ?? ''),
      orderDate: j['order_date'],
      status: status,
      billingDetails: j['billing_details'] ?? j['sl_no'],
    );
  }

  /// Two-letter initials from customer name
  String get initials {
    if (customerName == null || customerName!.trim().isEmpty) return '??';
    final parts = customerName!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return customerName!.substring(0, customerName!.length >= 2 ? 2 : 1).toUpperCase();
  }
}

// ── DashboardController ───────────────────────────────────────────────────────
class DashboardController extends GetxController {
  final _box = GetStorage();

  String get _token => _box.read('token') ?? '';
  String get _base  => baseUrl;

  // The company ID your app works with — adjust or read from storage if dynamic
  int get _companyId => _box.read('company_id') ?? 1;

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type':  'application/json',
    'Accept':        'application/json',
  };

  // ── Observable state ─────────────────────────────────────────────────────

  final isLoading          = true.obs;
  final error              = ''.obs;

  // Stats
  final todayOrdersCount   = 0.obs;
  final pendingCount       = 0.obs;
  final totalCustomers     = 0.obs;
  final lowStockCount      = 0.obs;

  // Recent orders (latest 5)
  final recentOrders       = <DashboardOrder>[].obs;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> loadDashboard() async {
    try {
      isLoading(true);
      error('');

      // Fire all three requests in parallel
      final results = await Future.wait([
        _fetchOrders(),
        _fetchCustomers(),
        _fetchProducts(),
      ]);

      final orders    = results[0] as List<DashboardOrder>;
      final custCount = results[1] as int;
      final lowStock  = results[2] as int;

      // Today's orders — filter by today's date
      final today = _todayString();
      final todayOrders = orders.where((o) {
        if (o.orderDate == null) return false;
        return o.orderDate!.startsWith(today);
      }).toList();

      todayOrdersCount.value = todayOrders.length;
      pendingCount.value     = orders.where((o) => o.status == 'Pending').length;
      totalCustomers.value   = custCount;
      lowStockCount.value    = lowStock;

      // Latest 5 orders (API already returns sorted by date desc ideally)
      recentOrders.assignAll(orders.take(5).toList());

    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading(false);
    }
  }

  // ── Private fetchers ──────────────────────────────────────────────────────

  Future<List<DashboardOrder>> _fetchOrders() async {
    final res = await http.get(
      Uri.parse('${_base}/orders/$_companyId'),
      headers: _headers,
    ).timeout(const Duration(seconds: 15));
    print(res);
    if (res.statusCode != 200) return [];

    final body = jsonDecode(res.body);
    List raw = [];

    // Handle common response shapes
    if (body is List) {
      raw = body;
    } else if (body['data'] is List) {
      raw = body['data'];
    } else if (body['data']?['orders'] is List) {
      raw = body['data']['orders'];
    } else if (body['orders'] is List) {
      raw = body['orders'];
    }

    return raw.map<DashboardOrder>((e) => DashboardOrder.fromJson(e)).toList();
  }

  Future<int> _fetchCustomers() async {
    try {
      final res = await http.get(
        Uri.parse('${_base}/customers'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      print(res);
      if (res.statusCode != 200) return 0;

      final body = jsonDecode(res.body);

      // If API returns total in meta
      if (body['meta']?['total'] != null) {
        return int.tryParse(body['meta']['total'].toString()) ?? 0;
      }
      if (body['total'] != null) {
        return int.tryParse(body['total'].toString()) ?? 0;
      }

      // Fallback: count the returned list
      List raw = [];
      if (body is List) raw = body;
      else if (body['data'] is List) raw = body['data'];
      else if (body['customers'] is List) raw = body['customers'];

      return raw.length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _fetchProducts() async {
    try {
      final res = await http.get(
        Uri.parse('${_base}/products'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      print(res);
      if (res.statusCode != 200) return 0;

      final body = jsonDecode(res.body);
      List raw = [];

      if (body is List) {
        raw = body;
      } else if (body['data']?['products'] is List) {
        raw = body['data']['products'];
      } else if (body['products'] is List) {
        raw = body['products'];
      } else if (body['data'] is List) {
        raw = body['data'];
      }

      // Count items where in_stock <= alert_qty (low stock)
      int low = 0;
      for (final item in raw) {
        final stock = int.tryParse(item['in_stock']?.toString() ?? '') ?? 0;
        final alert = int.tryParse(item['alert_qty']?.toString() ?? '') ?? 0;
        if (alert > 0 && stock <= alert) low++;
      }
      return low;
    } catch (_) {
      return 0;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Returns today as "YYYY-MM-DD" to match typical API date formats
  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
