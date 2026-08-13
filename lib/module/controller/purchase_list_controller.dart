import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../constants/api_path.dart';

class PurchaseListItem {
  final int id;
  final String purchaseDate;
  final String refNo;
  final String vendorName;
  final String notes;

  PurchaseListItem({
    required this.id,
    required this.purchaseDate,
    required this.refNo,
    required this.vendorName,
    required this.notes,
  });

  factory PurchaseListItem.fromJson(Map j) => PurchaseListItem(
    id: int.tryParse(j['id'].toString()) ?? 0,
    purchaseDate: j['purchase_date']?.toString() ?? '',
    refNo: j['ref_no']?.toString() ?? '',
    vendorName: j['vendor_name']?.toString() ?? '',
    notes: j['notes']?.toString() ?? '',
  );
}

class PurchaseListController extends GetxController {
  final box = GetStorage();
  String get token => box.read('token') ?? '';
  String get base => baseUrl;

  Map<String, String> get headers => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final purchases = <PurchaseListItem>[].obs;
  final isLoading = false.obs;
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    endDate.value = now;
    startDate.value = now.subtract(const Duration(days: 30));
    fetchPurchases();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> fetchPurchases() async {
    try {
      isLoading(true);
      final uri = Uri.parse('$base/purchase').replace(queryParameters: {
        if (startDate.value != null) 'start_date': _fmt(startDate.value!),
        if (endDate.value != null) 'end_date': _fmt(endDate.value!),
      });

      final response = await http.get(uri, headers: headers);
      final body = jsonDecode(response.body);
      final data = body['data'] ?? [];

      purchases.assignAll(
        (data as List).map((e) => PurchaseListItem.fromJson(e)).toList(),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red.shade100);
    } finally {
      isLoading(false);
    }
  }

  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      startDate.value = picked;
      fetchPurchases();
    }
  }

  Future<void> pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      endDate.value = picked;
      fetchPurchases();
    }
  }

  Future<bool> deletePurchase(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$base/purchase/$id'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        purchases.removeWhere((p) => p.id == id);
        Get.snackbar('Deleted', 'Purchase removed successfully');
        return true;
      }
      final body = jsonDecode(response.body);
      Get.snackbar('Error', body['message'] ?? 'Failed to delete',
          backgroundColor: Colors.red.shade100);
      return false;
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red.shade100);
      return false;
    }
  }
}