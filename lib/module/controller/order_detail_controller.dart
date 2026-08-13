import 'dart:convert';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../model/order_detail_model.dart';
import '../../../constants/api_path.dart';

class OrderDetailController extends GetxController {
  var isLoading = false.obs;
  var errorMsg = ''.obs;
  var order = Rxn<OrderDetailModel>();

  final box = GetStorage();
  String get _token => box.read('token') ?? '';

  Future<void> fetchDetail(int company, int orderId) async {
    try {
      isLoading(true);
      errorMsg('');

      final uri = Uri.parse(
          '${baseUrl}/orders/$company/detail/$orderId');

      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      });

      final body = json.decode(response.body);
      print(body);
      if (response.statusCode == 200) {
        try {
          // Test each sub-list individually to find which one fails
          final data = body['data'] ?? body;

          print('--- Testing items ---');
          for (final e in (data['items'] as List? ?? [])) {
            OrderItemDetail.fromJson(e);
          }
          print('items OK');

          print('--- Testing exchange_items ---');
          for (final e in (data['exchange_items'] as List? ?? [])) {
            ExchangeItemDetail.fromJson(e);
          }
          print('exchange_items OK');

          print('--- Testing payments ---');
          for (final e in (data['payments'] as List? ?? [])) {
            PaymentDetail.fromJson(e);
          }
          print('payments OK');

          print('--- Testing delivery_slots ---');
          for (final e in (data['delivery_slots'] ?? data['delivery_schedules'] ?? [])) {
            DeliverySlotDetail.fromJson(e);
          }
          print('delivery_slots OK');

          print('--- Testing main model ---');
          order.value = OrderDetailModel.fromJson(body);
          print('All OK');

        } catch (e, st) {
          print('PARSE ERROR: $e');
          print('STACKTRACE: $st'); // ← this will show exact model + line
        }
      }
    } catch (e) {
      print(e);
      errorMsg.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading(false);
    }
  }

  final isSendingMessage = false.obs;
  final isUpdatingBilling = false.obs;
  final isAssigningStaff = false.obs;

  Future<void> sendOrderMessage(int orderId) async {
    try {
      isSendingMessage(true);
      final res = await http.post(
        Uri.parse('${baseUrl}/orders/$orderId/send-message'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      print('>>> sendOrderMessage status: ${res.statusCode}');
      print('>>> sendOrderMessage body: ${res.body}');
      if (res.statusCode == 200) {
        Get.snackbar('Sent', 'Order message sent to customer.',
            backgroundColor: const Color(0xFFEAF3DE),
            colorText: const Color(0xFF3B6D11));
      } else {
        Get.snackbar('Error', 'Failed to send message.',
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
      }
    } catch (e) {
      print('>>> sendOrderMessage ERROR: $e');
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
    } finally {
      isSendingMessage(false);
    }
  }

  Future<void> sendDeliveryMessage(int orderId) async {
    try {
      isSendingMessage(true);
      final res = await http.post(
        Uri.parse('${baseUrl}/orders/$orderId/send-delivery-message'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (res.statusCode == 200) {
        Get.snackbar('Sent', 'Delivery message sent to staff.',
            backgroundColor: const Color(0xFFEAF3DE),
            colorText: const Color(0xFF3B6D11));
      } else {
        Get.snackbar('Error', 'Failed to send delivery message.',
            backgroundColor: const Color(0xFFFCEBEB),
            colorText: const Color(0xFFA32D2D));
      }
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
    } finally {
      isSendingMessage(false);
    }
  }

  Future<bool> updateBilling(int orderId, String billNo) async {
    try {
      isUpdatingBilling(true);
      final res = await http.post(
        Uri.parse('${baseUrl}/orders/$orderId/billing'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'billing_details': billNo,
          'billing_status': 'done',
        }),
      );
      if (res.statusCode == 200) {
        Get.snackbar('Success', 'Billing updated.',
            backgroundColor: const Color(0xFFEAF3DE),
            colorText: const Color(0xFF3B6D11));
        return true;
      }
      final body = json.decode(res.body);
      Get.snackbar('Error', body['message'] ?? 'Failed to update billing.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    } finally {
      isUpdatingBilling(false);
    }
  }

  Future<bool> assignInstallationStaff(int orderId, int staffId) async {
    try {
      isAssigningStaff(true);
      final res = await http.post(
        Uri.parse('${baseUrl}/orders/$orderId/assign-staff'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'installation_staff': staffId}),
      );
      if (res.statusCode == 200) {
        Get.snackbar('Success', 'Installation staff assigned.',
            backgroundColor: const Color(0xFFEAF3DE),
            colorText: const Color(0xFF3B6D11));
        return true;
      }
      final body = json.decode(res.body);
      Get.snackbar('Error', body['message'] ?? 'Failed to assign staff.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    } catch (_) {
      Get.snackbar('Error', 'Network error.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return false;
    } finally {
      isAssigningStaff(false);
    }
  }

  final staffList = <StaffPickOption>[].obs;
  final isLoadingStaff = false.obs;

  Future<void> loadStaffList(int company) async {
    try {
      isLoadingStaff(true);
      final res = await http.get(
        Uri.parse('${baseUrl}/orders/form-data/$company'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        final data = body['data'] ?? body;
        staffList.value = (data['staff'] as List? ?? [])
            .map((e) => StaffPickOption.fromJson(e))
            .toList();
      }
    } catch (_) {
    } finally {
      isLoadingStaff(false);
    }
  }

}
