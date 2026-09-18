import 'package:get/get.dart';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import '../model/order_model.dart';
import '../../utils/services/api/order_service.dart';

class OrderController extends GetxController {
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var orders = <OrderModel>[].obs;
  var errorMsg = ''.obs;
  var isUpdatingDelivery = false.obs;
  var deliveryErrorMsg = ''.obs;
  // Pagination
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  var totalCount = 0.obs;
  var hasMore = false.obs;

  // Filters
  var selectedCompany = 1.obs;
  var startDate = ''.obs;
  var endDate = ''.obs;

  final box = GetStorage();

  String get _token => box.read('token') ?? '';

  @override
  void onInit() {
    super.onInit();
    fetchOrders(reset: true);
  }

  Future<void> fetchOrders({bool reset = false}) async {
    try {
      if (reset) {
        currentPage.value = 1;
        orders.clear();
        isLoading(true);
      } else {
        if (isLoadingMore.value || !hasMore.value) return;
        isLoadingMore(true);
      }

      errorMsg('');

      final result = await OrderService.instance.getOrders(
        _token,
        selectedCompany.value,
        startDate: startDate.value.isNotEmpty ? startDate.value : null,
        endDate: endDate.value.isNotEmpty ? endDate.value : null,
        page: currentPage.value,
      );

      if (result['code'] == 200) {
        final parsed = OrderPaginationModel.fromJson(result['data']);
        print(result['data']);
        orders.addAll(parsed.orders);
        totalPages.value = parsed.pages;
        totalCount.value = parsed.total;
        hasMore.value = currentPage.value < parsed.pages;
        currentPage.value++;
      } else {
        errorMsg.value = result['data']?['message'] ?? 'Failed to load orders.';
      }
    } catch (e) {
      errorMsg.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading(false);
      isLoadingMore(false);
    }
  }

  void applyFilters({
    required int company,
    String start = '',
    String end = '',
  }) {
    selectedCompany.value = company;
    startDate.value = start;
    endDate.value = end;
    fetchOrders(reset: true);
  }

  void clearFilters() {
    startDate.value = '';
    endDate.value = '';
    fetchOrders(reset: true);
  }

  // ============================================================
// UPDATE DELIVERY
// ============================================================

  Future<bool> updateDelivery({
    required int orderId,
    required String deliveryDate,
    required File deliveryPhoto,
  }) async {
    try {
      isUpdatingDelivery(true);
      deliveryErrorMsg('');

      final result =
      await OrderService.instance.updateDelivery(
        token: _token,
        orderId: orderId,
        deliveryDate: deliveryDate,
        deliveryPhoto: deliveryPhoto,
      );

      print(
        'Update Delivery Result: $result',
      );

      if (result['code'] == 200) {

        // Refresh the order list from server.
        //
        // This makes sure delivery_status,
        // delivery_photo and delivery information
        // are coming from the backend.

        await fetchOrders(
          reset: true,
        );

        return true;
      }

      final data = result['data'];

      if (data is Map) {
        deliveryErrorMsg.value =
            data['message']?.toString() ??
                'Failed to update delivery.';
      } else {
        deliveryErrorMsg.value =
        'Failed to update delivery.';
      }

      return false;
    } catch (e) {
      print(
        'Controller updateDelivery Error: $e',
      );

      deliveryErrorMsg.value =
      'Something went wrong while updating delivery.';

      return false;
    } finally {
      isUpdatingDelivery(false);
    }
  }
}
