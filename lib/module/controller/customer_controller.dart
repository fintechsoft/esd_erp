import 'dart:convert';
import 'package:esderp/module/model/add_order_form_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../constants/api_path.dart';

class CustomerController extends GetxController {
  // ── Search state ──────────────────────────────────────────────
  var isSearching    = false.obs;
  var searchResults  = <CustomerOption>[].obs;
  var searchQuery    = ''.obs;
  var searchError    = ''.obs;

  // ── Detail state ──────────────────────────────────────────────
  var isLoadingDetail = false.obs;
  var customerDetail  = Rxn<CustomerDetail>();
  var detailError     = ''.obs;

  // ── Save state ────────────────────────────────────────────────
  var isSaving = false.obs;

  // ── Form controllers (add / edit) ─────────────────────────────
  final nameCtrl    = TextEditingController();
  final phoneCtrl   = TextEditingController();
  final phone2Ctrl  = TextEditingController();
  final emailCtrl   = TextEditingController();
  final addressCtrl = TextEditingController();

  final box = GetStorage();
  String get _token => box.read('token') ?? '';
  String get _base  => baseUrl;

  @override
  void onClose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    phone2Ctrl.dispose();
    emailCtrl.dispose();
    addressCtrl.dispose();
    super.onClose();
  }

  // ── Search ────────────────────────────────────────────────────
  Future<void> search(String q) async {
    q = q.trim();
    searchQuery.value = q;
    if (q.length < 2) {
      searchResults.clear();
      return;
    }
    try {
      isSearching(true);
      searchError('');
      final uri = Uri.parse('${_base}/customers')
          .replace(queryParameters: {'q': q, 'per_page': '30'});
      final res = await http.get(uri,
          headers: {'Authorization': 'Bearer $_token'});
      final body = json.decode(res.body);
      print(body);
      if (res.statusCode == 200) {
        final list = body['data']?['customers'] as List? ?? [];
        searchResults.value =
            list.map((e) => CustomerOption.fromJson(e)).toList();
      } else {
        searchError.value = body['message'] ?? 'Search failed.';
      }
    } catch (_) {
      searchError.value = 'Network error.';
    } finally {
      isSearching(false);
    }
  }

  void clearSearch() {
    searchResults.clear();
    searchQuery.value = '';
    searchError.value = '';
  }

  // ── Load detail ───────────────────────────────────────────────
  Future<void> loadDetail(int customerId) async {
    try {
      isLoadingDetail(true);
      detailError('');
      customerDetail.value = null;
      final uri = Uri.parse('${_base}/customers/$customerId');
      final res = await http.get(uri,
          headers: {'Authorization': 'Bearer $_token'});
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        customerDetail.value = CustomerDetail.fromJson(body);
      } else {
        detailError.value = body['message'] ?? 'Failed to load customer.';
      }
    } catch (_) {
      detailError.value = 'Network error.';
    } finally {
      isLoadingDetail(false);
    }
  }

  // ── Prefill edit form ─────────────────────────────────────────
  void prefillForm(CustomerOption c) {
    nameCtrl.text    = c.name;
    phoneCtrl.text   = c.phone;
    phone2Ctrl.text  = c.phone2  ?? '';
    emailCtrl.text   = c.email   ?? '';
    addressCtrl.text = c.address ?? '';
  }

  void clearForm() {
    nameCtrl.clear();
    phoneCtrl.clear();
    phone2Ctrl.clear();
    emailCtrl.clear();
    addressCtrl.clear();
  }

  // ── Validate ──────────────────────────────────────────────────
  String? validate() {
    if (nameCtrl.text.trim().isEmpty)  return 'Name is required.';
    if (phoneCtrl.text.trim().isEmpty) return 'Phone is required.';
    return null;
  }

  // ── Add customer ──────────────────────────────────────────────
  Future<CustomerOption?> addCustomer() async {
    final err = validate();
    if (err != null) {
      Get.snackbar('Error', err,
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return null;
    }
    try {
      isSaving(true);
      final res = await http.post(
        Uri.parse('${_base}/customers'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'name':    nameCtrl.text.trim(),
          'phone':   phoneCtrl.text.trim(),
          'phone2':  phone2Ctrl.text.trim(),
          'email':   emailCtrl.text.trim(),
          'address': addressCtrl.text.trim(),
        }),
      );
      final body = json.decode(res.body);
      if (res.statusCode == 201) {
        final c = CustomerOption.fromJson(body['data']);
        clearForm();
        return c;
      } else {
        Get.snackbar('Error', body['message'] ?? 'Failed to add customer.',
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
        return null;
      }
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return null;
    } finally {
      isSaving(false);
    }
  }

  // ── Edit customer ─────────────────────────────────────────────
  Future<CustomerOption?> editCustomer(int id) async {
    final err = validate();
    if (err != null) {
      Get.snackbar('Error', err,
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return null;
    }
    try {
      isSaving(true);
      final res = await http.put(
        Uri.parse('${_base}/customers/$id'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'name':    nameCtrl.text.trim(),
          'phone':   phoneCtrl.text.trim(),
          'phone2':  phone2Ctrl.text.trim(),
          'email':   emailCtrl.text.trim(),
          'address': addressCtrl.text.trim(),
        }),
      );
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        final c = CustomerOption.fromJson(body['data']);
        // Refresh detail if it's open
        if (customerDetail.value != null) await loadDetail(id);
        clearForm();
        return c;
      } else {
        Get.snackbar('Error', body['message'] ?? 'Failed to update customer.',
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
        return null;
      }
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return null;
    } finally {
      isSaving(false);
    }
  }
  Future<bool> addAddress({
    required int customerId,
    required List<String> addressTypes,
    required String address,
    required String city,
    required String state,
    required String pincode,
  }) async {
    try {
      print(json.encode({
        'address_types': addressTypes,
        'address': address,
        'city': city,
        'state': state,
        'pincode': pincode,
      }));
      final res = await http.post(
        Uri.parse('${_base}/customers/$customerId/addaddresses'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'address_types': addressTypes,
          'address': address,
          'city': city,
          'state': state,
          'pincode': pincode,
        }),
      );
      final body = json.decode(res.body);
      if (res.statusCode == 201) {
        return true;
      } else {
        Get.snackbar('Error', body['message'] ?? 'Failed to save address.',
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
        return false;
      }
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
  }
}
