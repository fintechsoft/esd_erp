import 'package:esderp/module/controller/purchase_list_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';

import 'add_purchase_page.dart';

class PurchaseListPage extends StatefulWidget {
  const PurchaseListPage({Key? key}) : super(key: key);

  @override
  State<PurchaseListPage> createState() => _PurchaseListPageState();
}

class _PurchaseListPageState extends State<PurchaseListPage> {
  final PurchaseListController _controller = Get.put(PurchaseListController());

  String _fmtDisplay(String raw) {
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Color(0xFF1C1C1E)),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Stock In / Purchases',
          style: GoogleFonts.jost(
            fontSize: getTextSize(17),
            fontWeight: FontWeight.w700,
            color: kDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF185FA5)),
            // In the list page's + button:
            onPressed: () async {
              final result = await Get.to(() => const AddPurchasePage());
              debugPrint('List page: Get.to() resolved with result = $result');
              if (result == true) _controller.fetchPurchases();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Date filter row ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Obx(() => _dateChip(
                    label: 'From',
                    value: _controller.startDate.value,
                    onTap: () => _controller.pickStartDate(context),
                  )),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(() => _dateChip(
                    label: 'To',
                    value: _controller.endDate.value,
                    onTap: () => _controller.pickEndDate(context),
                  )),
                ),
              ],
            ),
          ),

          // ── List ─────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_controller.purchases.isEmpty) {
                return Center(
                  child: Text(
                    'No purchases found',
                    style: GoogleFonts.jost(fontSize: 14, color: kLightText),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _controller.fetchPurchases,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: _controller.purchases.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final p = _controller.purchases[i];
                    return _purchaseCard(p);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _dateChip({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    final text = value == null
        ? 'Select'
        : '${value.day.toString().padLeft(2, '0')}-${value.month.toString().padLeft(2, '0')}-${value.year}';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E5EA)),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 14, color: kLightText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$label: $text',
                style: GoogleFonts.jost(fontSize: 12, color: kDark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _purchaseCard(PurchaseListItem p) {
    return GestureDetector(
      onTap: () async {
        // Get.snackbar('Error', p.id.toString(),
        //     backgroundColor: const Color(0xFFFCEBEB),
        //     colorText: const Color(0xFFA32D2D));
        final result = await Get.to(() => AddPurchasePage(purchaseId: p.id));
        if (result == true) _controller.fetchPurchases();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.refNo.isEmpty ? 'Ref #${p.id}' : p.refNo,
                    style: GoogleFonts.jost(
                      fontSize: getTextSize(14),
                      fontWeight: FontWeight.w700,
                      color: kDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.vendorName,
                    style: GoogleFonts.jost(fontSize: getTextSize(13), color: kLightText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _fmtDisplay(p.purchaseDate),
                    style: GoogleFonts.jost(fontSize: getTextSize(12), color: kLightText),
                  ),
                ],
              ),
            ),
            // IconButton(
            //   icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
            //   onPressed: () => _confirmDelete(p.id),
            // ),
            Icon(Icons.chevron_right, color: kLightText, size: 20),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(int id) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Purchase'),
        content: const Text('Are you sure you want to delete this purchase record?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              await _controller.deletePurchase(id);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
  }
}