import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/product_controller.dart';
import 'package:esderp/module/view/search/product_card.dart';
import 'package:esderp/module/view/search/product_search_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late ProductController controller;

  @override
  void initState() {
    super.initState();

    if (Get.isRegistered<ProductController>()) {
      controller = Get.find<ProductController>();
    } else {
      controller = Get.put(ProductController());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: SafeArea(
        child: Column(
        children: [
          _buildHeader(),
          // ── SEARCH BAR ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: ProductSearchBar(
              onSearch: controller.searchProducts,
              onClear: () => controller.clearFilters(),
            ),
          ),
          Obx(() {
            final total    = controller.allProducts.length;          // read plain list length via obs trigger
            final outStock = controller.allProducts.where((p) => (p.inStock ?? 0) == 0).length;
            final lowStock = controller.allProducts.where((p) {
              final s = p.inStock ?? 0;
              final a = p.alertQty ?? 0;
              return s > 0 && a > 0 && s <= a;
            }).length;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _summaryCard(
                    label: 'Products',
                    value: total.toString(),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  _summaryCard(
                    label: 'Out Stock',
                    value: outStock.toString(),
                    color: Colors.red,
                  ),
                  _summaryCard(
                    label: 'Low Stock',
                    value: lowStock.toString(),
                    color: Colors.orange,
                  ),
                ],
              ),
            );
          }),

          // ── FILTER CHIPS ────────────────────────────────────────────
          // FIX: Wrap in SizedBox so the Obx has a bounded height inside
          //      the Column and doesn't cause overflow during re-renders.
          SizedBox(
            height: 48,
            child: Obx(() {
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  FilterChip(
                    label: const Text('Low Stock'),
                    selected: controller.showLowStockOnly.value,
                    onSelected: (v) {
                      controller.showLowStockOnly(v);
                      controller.applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Out of Stock'),
                    selected: controller.showOutOfStockOnly.value,
                    onSelected: (v) {
                      controller.showOutOfStockOnly(v);
                      controller.applyFilters();
                    },
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 4),

          // ── PRODUCT LIST ────────────────────────────────────────────
          Expanded(
            child: Obx(() {

              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.error.isNotEmpty) {
                return Center(child: Text(controller.error.value));
              }

              if (controller.products.isEmpty) {
                return const Center(child: Text('No products found'));
              }

              return RefreshIndicator(
                onRefresh: controller.refreshProducts,
                child: ListView.builder(
                  itemCount: controller.products.length,
                  itemBuilder: (context, index) {
                    final product = controller.products[index];

                    return ProductCard(
                      product: product,

                      onTapInventory: () async {
                        await controller.loadInventory(product.id);
                        if (!context.mounted) return;
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => SizedBox(
                            height: MediaQuery.of(context).size.height * .85,
                            child: Obx(
                                  () => controller.isLoadingInventory.value
                                  ? const Center(child: CircularProgressIndicator())
                                  : controller.inventoryItems.isEmpty
                                  ? const Center(child: Text('No inventory items'))
                                  : ListView.builder(
                                itemCount: controller.inventoryItems.length,
                                itemBuilder: (_, i) {
                                  final item = controller.inventoryItems[i];
                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${product.code}-${item.slNo ?? "-"}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 5),
                                          Text('Status : ${item.stockStatus}'),
                                          Text('Warehouse : ${item.warehouseName ?? "-"}'),
                                          Text('Purchase Date : ${item.purchaseDate ?? "-"}'),
                                          Text('Vendor : ${item.vendorName ?? "-"}'),
                                          Text('Ref No : ${item.refNo ?? "-"}'),
                                          if (item.customerName != null) ...[
                                            const Divider(),
                                            Text('Customer : ${item.customerName}'),
                                            Text('Phone : ${item.customerPhone ?? "-"}'),
                                            Text('Bill No : ${item.billNo ?? "-"}'),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },

                      onTapHistory: () async {
                        await controller.loadHistory(product.id);
                        if (!context.mounted) return;
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => SizedBox(
                            height: MediaQuery.of(context).size.height * .90,
                            child: Obx(
                                  () => controller.isLoadingHistory.value
                                  ? const Center(child: CircularProgressIndicator())
                                  : ListView(
                                children: [
                                  const ListTile(
                                    title: Text('Purchase History',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18)),
                                  ),
                                  ...controller.purchaseHistory.map(
                                        (p) => Card(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 4),
                                      child: ListTile(
                                        title: Text(p.purchaseRefNo ?? '-'),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(p.vendorName ?? '-'),
                                            Text(p.purchaseDate ?? '-'),
                                            Text('Qty: ${p.qty ?? 0}'),
                                          ],
                                        ),
                                        trailing: Text('₹${p.price ?? 0}'),
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  const ListTile(
                                    title: Text('Order History',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18)),
                                  ),
                                  ...controller.orderHistory.map(
                                        (o) => Card(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 4),
                                      child: ExpansionTile(
                                        title: Text(o.customerName ?? '-'),
                                        subtitle: Text(o.orderDate ?? '-'),
                                        trailing: Text('₹${o.price ?? 0}'),
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text('Bill No : ${o.billingDetails ?? "-"}'),
                                                Text('Phone : ${o.customerPhone ?? "-"}'),
                                                const SizedBox(height: 8),
                                                ...o.items.map(
                                                      (item) => Padding(
                                                    padding:
                                                    const EdgeInsets.only(bottom: 4),
                                                    child: Text(
                                                      '${item.productName ?? "-"} (${item.slNo ?? "-"})  x${item.qty ?? 0}',
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },

                      onTapEdit: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Edit page not implemented yet'),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          Text('Product Search',
              style: GoogleFonts.jost(
                  fontSize: getTextSize(20),
                  fontWeight: FontWeight.w700,
                  color: kDark)),
        ],
      ),
    );
  }
  // ── HELPER WIDGET ────────────────────────────────────────────────────────
  Widget _summaryCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}