import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../model/add_order_form_model.dart';
import '../../../constants/api_path.dart';

class AddOrderController extends GetxController {
  // ── Loading states ────────────────────────────────────────────
  var isLoadingFormData = true.obs;
  var isLoadingAddresses = false.obs;
  var isLoadingSlots = false.obs;
  var isSubmitting = false.obs;
  var formError = ''.obs;

  // ── Form data from API ────────────────────────────────────────
  var formData = Rxn<OrderFormData>();

  // ── Selected values ───────────────────────────────────────────
  var selectedCustomer = Rxn<CustomerOption>();
  var selectedStaff = Rxn<StaffOption>();

  // Addresses — dropdown options per type
  var billingOptions = <AddressOption>[].obs;
  var shippingOptions = <AddressOption>[].obs;
  var installationOptions = <AddressOption>[].obs;

  // Address text controllers (editable textarea)
  final billingCtrl = TextEditingController();
  final shippingCtrl = TextEditingController();
  final installationCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  final deliveryInstCtrl = TextEditingController();

  // Delivery schedule
  var selectedDeliveryDate = Rxn<DateTime>();
  final availableSlots = <DeliverySlotOption>[].obs;
  var selectedSlotIds = <int>[].obs;

  // Dynamic line items
  var productLines = <OrderItemEntry>[OrderItemEntry()].obs;
  var exchangeLines = <ExchangeItemEntry>[].obs;
  var paymentLines = <PaymentEntry>[PaymentEntry()].obs;

  // Totals (computed)
  var subTotal = 0.0.obs;
  var exchangeSubTotal = 0.0.obs;
  var subTotalAfterExchange = 0.0.obs;
  var discount = 0.0.obs;
  var grandTotal = 0.0.obs;
  var totalPayment = 0.0.obs;

  final box = GetStorage();
  String get _token => box.read('token') ?? '';

  final int company;
  AddOrderController({required this.company});

  @override
  void onInit() {
    super.onInit();
    _loadFormData();
  }

  @override
  void onClose() {
    billingCtrl.dispose();
    shippingCtrl.dispose();
    installationCtrl.dispose();
    notesCtrl.dispose();
    deliveryInstCtrl.dispose();
    super.onClose();
  }

  // ── Load form reference data ──────────────────────────────────
  Future<void> _loadFormData() async {
    try {
      isLoadingFormData(true);
      formError('');
      final uri =
          Uri.parse('${baseUrl}/orders/form-data/$company');
      final res = await http.get(uri, headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      });
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        formData.value = OrderFormData.fromJson(body);
      } else {
        formError.value = body['message'] ?? 'Failed to load form data.';
      }
    } catch (e) {
      formError.value = 'Network error. Please try again.';
    } finally {
      isLoadingFormData(false);
    }
  }

  // ── Customer selected → load their addresses ──────────────────
  Future<void> onCustomerChanged(CustomerOption? customer) async {
    selectedCustomer.value = customer;
    billingOptions.clear();
    shippingOptions.clear();
    installationOptions.clear();
    billingCtrl.clear();
    shippingCtrl.clear();
    installationCtrl.clear();

    if (customer == null) return;

    try {
      isLoadingAddresses(true);
      final uri = Uri.parse(
          '${baseUrl}/customers/${customer.id}/addresses');
      final res = await http.get(uri, headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      });
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        final data = body['data'] ?? body;
        final addresses = data['addresses'] ?? {};

        billingOptions.value = (addresses['billing'] as List? ?? [])
            .map((e) => AddressOption.fromJson(e))
            .toList();
        shippingOptions.value = (addresses['delivery'] as List? ?? [])
            .map((e) => AddressOption.fromJson(e))
            .toList();
        installationOptions.value = (addresses['installation'] as List? ?? [])
            .map((e) => AddressOption.fromJson(e))
            .toList();
      }
    } catch (_) {
    } finally {
      isLoadingAddresses(false);
    }
  }

  // ── Delivery date selected → load available slots ─────────────
  // Future<void> onDeliveryDateChanged(DateTime date) async {
  //   selectedDeliveryDate.value = date;
  //   selectedSlotIds.clear();
  //   availableSlots.clear();
  //   try {
  //     isLoadingSlots(true);
  //     final dateStr =
  //         '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  //     final uri = Uri.parse(
  //         '${baseUrl}/orders/slots?delivery_date=$dateStr');
  //     final res = await http.get(uri, headers: {
  //       'Authorization': 'Bearer $_token',
  //       'Content-Type': 'application/json',
  //     });
  //     final body = json.decode(res.body);
  //     print(body);
  //     if (res.statusCode == 200) {
  //       final slots =
  //           (body['data']?['slots'] as List? ?? []);
  //       availableSlots.value =
  //           slots.map((e) => DeliverySlotOption.fromJson(e)).toList();
  //     }
  //   } catch (_) {
  //   } finally {
  //     isLoadingSlots(false);
  //   }
  // }
  Future<void> onDeliveryDateChanged(DateTime date) async {
    isLoadingSlots(true);
    selectedDeliveryDate.value = date;
    selectedSlotIds.clear();
    availableSlots.clear();

    try {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      print('>>> FETCHING SLOTS FOR: $dateStr');

      final uri = Uri.parse('${baseUrl}/orders/slots?delivery_date=$dateStr');

      print('>>> URI: $uri');

      final res = await http.get(uri, headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      });

      print('>>> STATUS CODE: ${res.statusCode}');
      print('>>> RAW BODY: ${res.body}');

      final body = json.decode(res.body) as Map<String, dynamic>;

      print('>>> DECODED BODY: $body');

      if (res.statusCode == 200) {
        final data = body['data'];
        print('>>> DATA FIELD: $data');

        final slotsList = data?['slots'];
        print('>>> SLOTS FIELD: $slotsList');
        print('>>> SLOTS TYPE: ${slotsList.runtimeType}');

        final rawSlots = slotsList as List<dynamic>? ?? [];
        print('>>> RAW SLOTS LENGTH: ${rawSlots.length}');

        if (rawSlots.isNotEmpty) {
          print('>>> FIRST SLOT RAW: ${rawSlots.first}');
        }

        final parsed = rawSlots
            .map((e) => DeliverySlotOption.fromJson(e as Map<String, dynamic>))
            .toList();

        print('>>> PARSED LENGTH: ${parsed.length}');
        if (parsed.isNotEmpty) {
          print('>>> FIRST PARSED: id=${parsed.first.id} label=${parsed.first.label}');
        }

        availableSlots.assignAll(parsed);

        print('>>> availableSlots.length AFTER assignAll: ${availableSlots.length}');
      }
    } catch (e, st) {
      print('>>> ERROR: $e');
      print('>>> STACKTRACE: $st');
    } finally {
      isLoadingSlots(false);
      print('>>> isLoadingSlots set to false');
      print('>>> availableSlots.length AT END: ${availableSlots.length}');
      print('>>> selectedDeliveryDate: ${selectedDeliveryDate.value}');
    }
  }
  void toggleSlot(int slotId) {
    if (selectedSlotIds.contains(slotId)) {
      selectedSlotIds.remove(slotId);
    } else {
      selectedSlotIds.add(slotId);
    }
  }

  // ── Product lines ─────────────────────────────────────────────
  void addProductLine() => productLines.add(OrderItemEntry());

  void removeProductLine(int index) {
    if (productLines.length > 1) {
      productLines.removeAt(index);
      recalculate();
    }
  }

  void setProductLineProduct(int index, ProductInvOption? p) {
    productLines[index].product = p;
    productLines.refresh();
    recalculate();
  }

  void setProductLinePrice(int index, double price) {
    productLines[index].price = price;
    productLines.refresh();
    recalculate();
  }

  // ── Exchange lines ────────────────────────────────────────────
  void addExchangeLine() => exchangeLines.add(ExchangeItemEntry());

  void removeExchangeLine(int index) {
    exchangeLines.removeAt(index);
    recalculate();
  }

  void setExchangeProduct(int index, ExchangeProductOption? p) {
    exchangeLines[index].product = p;
    exchangeLines.refresh();
  }

  void setExchangeQty(int index, int qty) {
    exchangeLines[index].qty = qty;
    exchangeLines.refresh();
    recalculate();
  }

  void setExchangePrice(int index, double price) {
    exchangeLines[index].price = price;
    exchangeLines.refresh();
    recalculate();
  }

  // ── Payment lines ─────────────────────────────────────────────
  void addPaymentLine() => paymentLines.add(PaymentEntry());

  void removePaymentLine(int index) {
    if (paymentLines.length > 1) {
      paymentLines.removeAt(index);
      recalculate();
    }
  }

  void setPaymentMode(int index, PaymentModeOption? m) {
    paymentLines[index].mode = m;
    paymentLines.refresh();
  }

  void setPaymentAmount(int index, double amount) {
    paymentLines[index].amount = amount;
    paymentLines.refresh();
    recalculate();
  }

  void setPaymentDetails(int index, String details) {
    paymentLines[index].details = details;
    paymentLines.refresh();
  }

  // ── Recalculate totals ────────────────────────────────────────
  void recalculate() {
    double st = 0;
    for (final line in productLines) {
      st += line.price;
    }
    subTotal.value = st;

    double ext = 0;
    for (final line in exchangeLines) {
      ext += line.qty * line.price;
    }
    exchangeSubTotal.value = ext;

    subTotalAfterExchange.value = st - ext;
    grandTotal.value = subTotalAfterExchange.value - discount.value;

    double tp = 0;
    for (final p in paymentLines) {
      tp += p.amount;
    }
    totalPayment.value = tp;
  }

  void setDiscount(double d) {
    discount.value = d;
    recalculate();
  }

  // ── Payment balance state ─────────────────────────────────────
  // -1 = under, 0 = matched, 1 = over
  int get paymentStatus {
    final diff = totalPayment.value - grandTotal.value;
    if (diff.abs() <= 1) return 0;
    if (diff < 0) return -1;
    return 1;
  }

  double get paymentDifference =>
      (totalPayment.value - grandTotal.value).abs();

  // ── Submit ────────────────────────────────────────────────────
  Future<bool> submitOrder() async {
    // Client-side validation
    if (selectedCustomer.value == null) {
      Get.snackbar('Error', 'Please select a customer.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
    if (billingCtrl.text.trim().isEmpty ||
        shippingCtrl.text.trim().isEmpty ||
        installationCtrl.text.trim().isEmpty) {
      Get.snackbar('Error', 'All three addresses are required.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
    if (productLines.any((l) => l.product == null || l.price <= 0)) {
      Get.snackbar('Error', 'All product lines need a product and price.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
    if (paymentLines.any((p) => p.mode == null || p.amount <= 0)) {
      Get.snackbar('Error', 'All payment rows need a mode and amount.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
    if (paymentStatus != 0) {
      Get.snackbar('Error',
          paymentStatus == -1
              ? 'Payment total is less than grand total.'
              : 'Payment total exceeds grand total.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }
    if (selectedStaff.value == null) {
      Get.snackbar('Error', 'Please select finalizing staff.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    }

    try {
      isSubmitting(true);

      final deliveryDateStr = selectedDeliveryDate.value == null
          ? null
          : '${selectedDeliveryDate.value!.year}-${selectedDeliveryDate.value!.month.toString().padLeft(2, '0')}-${selectedDeliveryDate.value!.day.toString().padLeft(2, '0')}';

      final body = {
        'customer_id': selectedCustomer.value!.id,
        'billing_add': billingCtrl.text.trim(),
        'shipping_add': shippingCtrl.text.trim(),
        'installation_add': installationCtrl.text.trim(),
        'staff_id': selectedStaff.value!.id,
        'discount': discount.value,
        'notes': notesCtrl.text.trim(),
        'delivery_inst': deliveryInstCtrl.text.trim(),
        if (deliveryDateStr != null) 'delivery_date': deliveryDateStr,
        if (selectedSlotIds.isNotEmpty) 'delivery_slots': selectedSlotIds,
        'items': productLines
            .map((l) => {
                  'inv_id': l.product!.id,
                  'price': l.price,
                })
            .toList(),
        'exchange_items': exchangeLines
            .map((e) => {
                  'ex_product_id': e.product!.id,
                  'qty': e.qty,
                  'price': e.price,
                })
            .toList(),
        'payments': paymentLines
            .map((p) => {
                  'payment_mode_id': p.mode!.id,
                  'amount': p.amount,
                  'details': p.details,
                })
            .toList(),
      };
      print('>>> FULL BODY: ${json.encode(body)}'); // ← add this line
      final res = await http.post(
        Uri.parse('${baseUrl}/orders/$company'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      final resBody = json.decode(res.body);
      print(resBody);
      if (res.statusCode == 201 || res.statusCode == 200) {
        return true;
      } else {
        final msg = resBody['message'] ?? 'Failed to create order.';
        Get.snackbar('Error', msg,
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error. Please try again.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    } finally {
      isSubmitting(false);
    }
  }
}
