import 'dart:convert';

import 'package:esderp/module/model/Vendor.dart';
import 'package:esderp/module/model/warehouse.dart';
import 'package:esderp/module/view/purchase/add_purchase_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../constants/api_path.dart';


class PurchaseController extends GetxController {
  final box = GetStorage();

  String get token => box.read('token') ?? '';
  String get base => baseUrl;

  Map<String, String> get headers => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ==================================================
  // FORM
  // ==================================================

  final formKey = GlobalKey<FormState>();

  final dateCtrl = TextEditingController();
  final refCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  final selectedVendor = Rxn<Vendor>();
  final selectedWarehouse = Rxn<Warehouse>();

  // ==================================================
  // DATA
  // ==================================================

  final vendors = <Vendor>[].obs;
  final warehouses = <Warehouse>[].obs;
  final products = <ProductOption>[].obs;

  final lines = <PurchaseLine>[].obs;

  final isLoading = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    dateCtrl.text = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    lines.add(PurchaseLine());
    loadFormData();
  }

  @override
  void onClose() {
    dateCtrl.dispose();
    refCtrl.dispose();
    notesCtrl.dispose();

    for (final line in lines) {
      line.dispose();
    }

    super.onClose();
  }

  // ==================================================
  // LOAD FORM DATA
  // ==================================================

  Future<void> loadFormData() async {
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse('${base}/purchase/form-data'),
        headers: headers,
      );

      final body = jsonDecode(response.body);

      final data = body['data'] ?? body;

      vendors.assignAll(
        (data['vendors'] as List? ?? [])
            .map((e) => Vendor.fromJson(e))
            .toList(),
      );

      warehouses.assignAll(
        (data['warehouses'] as List? ?? [])
            .map((e) => Warehouse.fromJson(e))
            .toList(),
      );

      products.assignAll(
        (data['products'] as List? ?? [])
            .map((e) => ProductOption.fromJson(e))
            .toList(),
      );
    } catch (e) {
      showError(e.toString());
    } finally {
      isLoading(false);
    }
  }

  // ==================================================
  // PRODUCT LINES
  // ==================================================

  void addProductLine() {
    lines.add(PurchaseLine());
    print("Line Added");
  }

  void removeProductLine(int index) {
    if (lines.length <= 1) return;

    lines[index].dispose();
    lines.removeAt(index);
  }

  void updateQty(
      PurchaseLine line,
      String value,
      ) {
    line.updateSerials();
    lines.refresh();
  }

  // ==================================================
  // SERIAL CHECK
  // ==================================================

  Future<bool> checkSerial(
      String serial,
      int productId,
      ) async {
    try {
      final uri = Uri.parse(
        '${base}/purchase/check-serial',
      ).replace(
        queryParameters: {
          'serial': serial,
          'product_id': productId.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: headers,
      );

      final body = jsonDecode(response.body);

      return body['available'] == true;
    } catch (_) {
      return true;
    }
  }

  Future<String?> validateSerial({
    required TextEditingController current,
    required List<TextEditingController> all,
    required int productId,
  }) async {
    final serial =
    current.text.trim().toLowerCase();

    if (serial.isEmpty) {
      return null;
    }

    final duplicate = all
        .where((e) => e != current)
        .any(
          (e) =>
      e.text.trim().toLowerCase() ==
          serial,
    );

    if (duplicate) {
      return 'Duplicate serial in this entry';
    }

    final available =
    await checkSerial(serial, productId);

    if (!available) {
      return 'Serial already exists';
    }

    return null;
  }

  // ==================================================
  // DATE PICKER
  // ==================================================

  Future<void> pickDate(
      BuildContext context,
      ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      dateCtrl.text =
      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  // ==================================================
  // SUBMIT
  // ==================================================


  // Future<bool> submit() async {
  //   if (!formKey.currentState!.validate()) {
  //     return false;
  //   }
  //
  //   if (selectedVendor.value == null) {
  //     showError('Please select vendor');
  //     return false;
  //   }
  //
  //   if (selectedWarehouse.value == null) {
  //     showError('Please select warehouse');
  //     return false;
  //   }
  //
  //   for (final line in lines) {
  //     if (line.product == null) {
  //       showError('Please select product');
  //       return false;
  //     }
  //
  //     final qty = int.tryParse(line.qtyCtrl.text) ?? 0;
  //     if (qty <= 0) {
  //       showError('Quantity must be greater than 0');
  //       return false;
  //     }
  //   }
  //
  //   try {
  //     isSubmitting(true);
  //
  //     final payload = {
  //       'vendor_id': selectedVendor.value!.id,
  //       'warehouse_id': selectedWarehouse.value!.id,
  //       'purchase_date': dateCtrl.text.trim(),
  //       'ref_no': refCtrl.text.trim(),
  //       'notes': notesCtrl.text.trim(),
  //       'products': lines.map((line) {
  //         return {
  //           'product_id': line.product!.id,
  //           'price': double.tryParse(line.priceCtrl.text) ?? 0,
  //           'qty': int.tryParse(line.qtyCtrl.text) ?? 0,
  //           'tax': 0,
  //           'serials': line.serialCtrls.map((e) => e.text.trim()).toList(),
  //         };
  //       }).toList(),
  //     };
  //
  //     final isEdit = isEditMode.value && editingId.value != null;
  //     final url = isEdit ? '$base/purchase/${editingId.value}' : '$base/purchase';
  //
  //     final response = isEdit
  //         ? await http.put(Uri.parse(url), headers: headers, body: jsonEncode(payload))
  //         : await http.post(Uri.parse(url), headers: headers, body: jsonEncode(payload));
  //
  //     final body = jsonDecode(response.body);
  //     print(body);
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       print(body['message']);
  //       showSuccess(body['message'] ?? (isEdit ? 'Purchase Updated Successfully' : 'Purchase Saved Successfully'));
  //       return true;
  //     }
  //
  //     showError(body['message'] ?? 'Failed to save purchase');
  //     print("I am False");
  //     return false;
  //   } catch (e) {
  //     showError(e.toString());
  //     return false;
  //   } finally {
  //     isSubmitting(false);
  //   }
  // }

  Future<bool> submit() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    if (selectedVendor.value == null) {
      showError('Please select vendor');
      return false;
    }

    if (selectedWarehouse.value == null) {
      showError('Please select warehouse');
      return false;
    }

    for (final line in lines) {
      if (line.product == null) {
        showError('Please select product');
        return false;
      }

      final qty = int.tryParse(line.qtyCtrl.text) ?? 0;
      if (qty <= 0) {
        showError('Quantity must be greater than 0');
        return false;
      }
    }

    if (isSubmitting.value) {
      // Already mid-submit — ignore the extra tap instead of firing a
      // second overlapping request.
      return false;
    }

    try {
      isSubmitting(true);

      final payload = {
        'vendor_id': selectedVendor.value!.id,
        'warehouse_id': selectedWarehouse.value!.id,
        'purchase_date': dateCtrl.text.trim(),
        'ref_no': refCtrl.text.trim(),
        'notes': notesCtrl.text.trim(),
        'products': lines.map((line) {
          return {
            'product_id': line.product!.id,
            'price': double.tryParse(line.priceCtrl.text) ?? 0,
            'qty': int.tryParse(line.qtyCtrl.text) ?? 0,
            'tax': 0,
            'serials': line.serialCtrls.map((e) => e.text.trim()).toList(),
          };
        }).toList(),
      };

      final isEdit = isEditMode.value && editingId.value != null;
      final url = isEdit ? '$base/purchase/${editingId.value}' : '$base/purchase';

      final response = isEdit
          ? await http.put(Uri.parse(url), headers: headers, body: jsonEncode(payload))
          : await http.post(Uri.parse(url), headers: headers, body: jsonEncode(payload));

      debugPrint('Purchase submit → ${response.statusCode}: ${response.body}');

      Map<String, dynamic> body;
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        // Response wasn't valid JSON — usually a PHP warning/notice got
        // printed before the JSON output. Surface the raw status so it's
        // obvious this is a backend issue, not a silent no-op.
        showError('Unexpected server response (status ${response.statusCode}). Check the API logs.');
        return false;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        showSuccess(body['message']?.toString() ?? (isEdit ? 'Purchase Updated Successfully' : 'Purchase Saved Successfully'));
        return true;
      }

      showError(body['message']?.toString() ?? 'Failed to save purchase (status ${response.statusCode})');
      return false;
    } catch (e) {
      showError(e.toString());
      return false;
    } finally {
      isSubmitting(false);
    }
  }

  // ==================================================
  // HELPERS
  // ==================================================

  void showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition:
      SnackPosition.BOTTOM,
    );
  }

  void showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition:
      SnackPosition.BOTTOM,
      backgroundColor:
      Colors.red.shade100,
    );
  }

  final isEditMode = false.obs;
  final editingId = Rxn<int>();

  // ==================================================
  // LOAD EXISTING PURCHASE (EDIT MODE)
  // ==================================================

  Future<void> loadPurchaseForEdit(int id) async {
  try {
  isLoading(true);
  isEditMode(true);
  editingId.value = id;

  final response = await http.get(
  Uri.parse('$base/purchase/$id'),
  headers: headers,
  );
  final body = jsonDecode(response.body);
  final data = body['data'] ?? {};

  final purchase = data['purchase'] ?? {};
  final purchaseLines = (data['lines'] as List? ?? []);
  final serialRows = (data['serials'] as List? ?? []);

  dateCtrl.text = purchase['purchase_date']?.toString() ?? '';
  refCtrl.text = purchase['ref_no']?.toString() ?? '';
  notesCtrl.text = purchase['notes']?.toString() ?? '';

  // vendor/warehouse selected after form-data (vendors/warehouses) is loaded
  final vendorId = int.tryParse(purchase['vendor_id']?.toString() ?? '');
  final warehouseId = int.tryParse(purchase['warehouse']?.toString() ?? '');

  // clear default empty line, rebuild from purchaseLines
  for (final l in lines) l.dispose();
  lines.clear();

  for (final line in purchaseLines) {
  final productId = int.tryParse(line['product_id'].toString());
  final qty = int.tryParse(line['qty'].toString()) ?? 0;
  final price = line['price']?.toString() ?? '0';

  final product = products.firstWhereOrNull((p) => p.id == productId);

  final pl = PurchaseLine();
  pl.product = product;
  pl.priceCtrl.text = price;
  pl.qtyCtrl.text = qty.toString();

  // attach serials belonging to this product within this purchase
  final mySerials = serialRows
      .where((s) => int.tryParse(s['product_id'].toString()) == productId)
      .map((s) => s['sl_no']?.toString() ?? '')
      .toList();

  pl.updateSerials();
  for (var i = 0; i < pl.serialCtrls.length; i++) {
  pl.serialCtrls[i].text = i < mySerials.length ? mySerials[i] : '';
  }

  lines.add(pl);
  }

  if (lines.isEmpty) lines.add(PurchaseLine());

  // set vendor/warehouse selection once dropdown data is in
  if (vendorId != null) {
  selectedVendor.value = vendors.firstWhereOrNull((v) => v.id == vendorId);
  }
  if (warehouseId != null) {
  selectedWarehouse.value = warehouses.firstWhereOrNull((w) => w.id == warehouseId);
  }
  } catch (e) {
  showError(e.toString());
  } finally {
  isLoading(false);
  }
  }

  // ==================================================
  // RESET (for reuse if controller is kept alive between add/edit visits)
  // ==================================================

  void resetForm() {
  isEditMode(false);
  editingId.value = null;
  selectedVendor.value = null;
  selectedWarehouse.value = null;
  dateCtrl.text = '';
  refCtrl.text = '';
  notesCtrl.text = '';
  for (final l in lines) l.dispose();
  lines.clear();
  lines.add(PurchaseLine());

  final now = DateTime.now();
  dateCtrl.text =
  '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}