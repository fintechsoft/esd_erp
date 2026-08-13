import 'dart:convert';

import 'package:esderp/module/model/product.dart';
import 'package:esderp/module/model/product_history_model.dart';
import 'package:esderp/module/model/product_inv_model.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../constants/api_path.dart';

class ProductController extends GetxController {
  final box = GetStorage();

  String get _token => box.read('token') ?? '';
  String get _base => baseUrl;


  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ==========================================================
  // PRODUCT LIST
  // ==========================================================

  final products = <Product>[].obs;
  final allProducts = <Product>[].obs;

  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final error = ''.obs;

  final searchText = ''.obs;
  final selectedCategory = ''.obs;

  // ==========================================================
  // PRODUCT DETAIL
  // ==========================================================

  final selectedProduct = Rxn<Product>();

  // ==========================================================
  // INVENTORY
  // ==========================================================

  final inventoryItems = <ProductInvItem>[].obs;
  final isLoadingInventory = false.obs;

  // ==========================================================
  // HISTORY
  // ==========================================================

  final purchaseHistory = <PurchaseHistoryItem>[].obs;
  final orderHistory = <OrderHistoryItem>[].obs;
  final isLoadingHistory = false.obs;

  // ==========================================================
  // FILTERS
  // ==========================================================

  final showLowStockOnly = false.obs;
  final showOutOfStockOnly = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  // ==========================================================
  // PRODUCTS
  // ==========================================================

  Future<void> loadProducts({
    String? category,
    String? search,
  }) async {
    try {
      isLoading(true);
      error('');

      final uri = Uri.parse(
        '${_base}/products',
      ).replace(
        queryParameters: {
          if (category != null && category.isNotEmpty)
            'category': category,
          if (search != null && search.isNotEmpty)
            'q': search,
        },
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Server Error (${response.statusCode})',
        );
      }

      final body = jsonDecode(response.body);

      List data = [];

      if (body['data'] != null &&
          body['data']['products'] != null) {
        data = body['data']['products'];
      } else if (body['products'] != null) {
        data = body['products'];
      } else if (body is List) {
        data = body;
      }

      final loadedProducts = data
          .map<Product>(
            (e) => Product.fromJson(e),
      )
          .toList();

      products.assignAll(loadedProducts);

      allProducts.assignAll(loadedProducts);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading(false);
    }
  }

  Future<void> refreshProducts() async {
    isRefreshing(true);

    await loadProducts(
      category: selectedCategory.value.isEmpty
          ? null
          : selectedCategory.value,
    );

    isRefreshing(false);
  }

  // ==========================================================
  // PRODUCT DETAIL
  // ==========================================================

  Future<void> loadProductDetail(
      int productId,
      ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${_base}/products/$productId',
        ),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception('Product not found');
      }

      final body = jsonDecode(response.body);

      final data = body['data'] ?? body;

      selectedProduct.value =
          Product.fromJson(data);
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
      );
    }
  }

  // ==========================================================
  // SEARCH
  // ==========================================================

  void searchProducts(String keyword) {
    searchText.value = keyword;

    if (keyword.trim().isEmpty) {
      applyFilters();
      return;
    }

    final q = keyword.toLowerCase();

    final filtered = allProducts.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.code.toLowerCase().contains(q) ||
          (p.brandName ?? '')
              .toLowerCase()
              .contains(q) ||
          (p.categoryName ?? '')
              .toLowerCase()
              .contains(q) ||
          (p.subcategoryName ?? '')
              .toLowerCase()
              .contains(q);
    }).toList();

    products.assignAll(filtered);
  }

  // ==========================================================
  // FILTERS
  // ==========================================================

  void applyFilters() {
    List<Product> filtered = List<Product>.from(allProducts.toList());

    if (showOutOfStockOnly.value) {
      filtered = filtered
          .where(
            (p) => (p.inStock ?? 0) == 0,
      )
          .toList();
    }

    if (showLowStockOnly.value) {
      filtered = filtered.where((p) {
        final stock = p.inStock ?? 0;
        final alert = p.alertQty ?? 0;

        return stock > 0 && stock <= alert;
      }).toList();
    }

    if (searchText.value.isNotEmpty) {
      final q = searchText.value.toLowerCase();

      filtered = filtered.where((p) {
        return p.name
            .toLowerCase()
            .contains(q) ||
            p.code
                .toLowerCase()
                .contains(q) ||
            (p.brandName ?? '')
                .toLowerCase()
                .contains(q);
      }).toList();
    }

    products.assignAll(filtered);
  }

  void clearFilters() {
    showLowStockOnly(false);
    showOutOfStockOnly(false);
    searchText('');
    products.assignAll(allProducts.toList());
  }

  // ==========================================================
  // SKU CHECK
  // ==========================================================

  Future<bool> checkSkuAvailable(
      String sku, {
        int? editId,
      }) async {
    try {
      final uri = Uri.parse(
        '${_base}/products/check-sku',
      ).replace(
        queryParameters: {
          'sku': sku,
          if (editId != null)
            'edit_id': editId.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode != 200) {
        return false;
      }

      final body = jsonDecode(response.body);

      if (body['data'] != null) {
        return body['data']['available'] ??
            false;
      }

      return body['available'] ?? false;
    } catch (_) {
      return false;
    }
  }

  // ==========================================================
  // INVENTORY
  // ==========================================================

  Future<void> loadInventory(
      int productId,
      ) async {
    try {
      isLoadingInventory(true);

      inventoryItems.clear();

      final response = await http.get(
        Uri.parse(
          '${_base}/products/$productId/inventory',
        ),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load inventory',
        );
      }

      final body = jsonDecode(response.body);

      List data = [];

      if (body['data'] is List) {
        data = body['data'];
      } else if (body['data']?['inventory']
      is List) {
        data = body['data']['inventory'];
      }

      inventoryItems.assignAll(
        data
            .map<ProductInvItem>(
              (e) => ProductInvItem.fromJson(e),
        )
            .toList(),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
      );
    } finally {
      isLoadingInventory(false);
    }
  }

  // ==========================================================
  // UPDATE STATUS
  // ==========================================================

  Future<bool> updateStatus({
    required int id,
    required String status,
    required int value,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${_base}/products/inventory/status',
        ),
        headers: _headers,
        body: jsonEncode({
          'id': id,
          'status': status,
          'value': value,
        }),
      );

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==========================================================
  // HISTORY
  // ==========================================================

  Future<void> loadHistory(
      int productId,
      ) async {
    try {
      isLoadingHistory(true);

      purchaseHistory.clear();
      orderHistory.clear();

      final response = await http.get(
        Uri.parse(
          '${_base}/products/$productId/history',
        ),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load history',
        );
      }

      final body = jsonDecode(response.body);

      final data = body['data'] ?? {};

      purchaseHistory.assignAll(
        (data['purchases'] as List? ?? [])
            .map(
              (e) =>
              PurchaseHistoryItem.fromJson(
                e,
              ),
        )
            .toList(),
      );

      orderHistory.assignAll(
        (data['orders'] as List? ?? [])
            .map(
              (e) =>
              OrderHistoryItem.fromJson(e),
        )
            .toList(),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
      );
    } finally {
      isLoadingHistory(false);
    }
  }

  // ==========================================================
  // HELPERS
  // ==========================================================

  int get totalProducts =>
      allProducts.length;

  int get totalOutOfStock =>
      allProducts
          .where(
            (p) => (p.inStock ?? 0) == 0,
      )
          .length;

  int get totalLowStock =>
      allProducts.where((p) {
        final stock = p.inStock ?? 0;
        final alert = p.alertQty ?? 0;

        return stock > 0 &&
            alert > 0 &&
            stock <= alert;
      }).length;
}