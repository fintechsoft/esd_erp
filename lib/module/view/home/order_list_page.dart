import 'package:esderp/module/controller/order_detail_controller.dart';
import 'package:esderp/module/model/order_detail_model.dart';
import 'package:esderp/module/view/details/order_detail_page.dart';
import 'package:esderp/module/view/home/add_order_page.dart';
import 'package:esderp/utils/helper/pdf_launcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/order_list_controller.dart';
import 'package:esderp/module/model/order_model.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({Key? key}) : super(key: key);

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  late final OrderController _ctrl;
  final ScrollController _scrollCtrl = ScrollController();

  // Company tabs
  final List<Map<String, dynamic>> _companies = [
    {'id': 1, 'label': 'ESD'},
    {'id': 2, 'label': 'Himani'},
    {'id': 3, 'label': 'EP'},
  ];

  DateTime? _pickedStart;
  DateTime? _pickedEnd;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.put(OrderController());
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      _ctrl.fetchOrders();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ─── Date picker helper ───────────────────────────────────────────────────
  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_pickedStart ?? now.subtract(const Duration(days: 30)))
          : (_pickedEnd ?? now),
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF185FA5)),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _pickedStart = picked;
      } else {
        _pickedEnd = picked;
      }
    });
  }

  String _fmt(DateTime? d) =>
      d == null ? '' : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _fmtDisplay(DateTime? d) =>
      d == null ? 'Select' : '${d.day}/${d.month}/${d.year}';

  void _applyFilters() {
    _ctrl.applyFilters(
      company: _ctrl.selectedCompany.value,
      start: _fmt(_pickedStart),
      end: _fmt(_pickedEnd),
    );
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _pickedStart = null;
      _pickedEnd = null;
    });
    _ctrl.clearFilters();
    Navigator.pop(context);
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter Orders',
                      style: GoogleFonts.jost(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kDark)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              getVerticalSpace(16),
              Text('Company',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kLightText)),
              getVerticalSpace(8),
              Obx(() => Row(
                    children: _companies.map((c) {
                      final selected =
                          _ctrl.selectedCompany.value == c['id'];
                      return GestureDetector(
                        onTap: () => _ctrl.selectedCompany.value = c['id'],
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF185FA5)
                                : const Color(0xFFF0F0F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            c['label'],
                            style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : kDark,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  )),
              getVerticalSpace(16),
              Text('Date Range',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kLightText)),
              getVerticalSpace(8),
              Row(
                children: [
                  Expanded(
                    child: _DatePickerTile(
                      label: 'Start',
                      value: _fmtDisplay(_pickedStart),
                      onTap: () async {
                        await _pickDate(true);
                        setSheetState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerTile(
                      label: 'End',
                      value: _fmtDisplay(_pickedEnd),
                      onTap: () async {
                        await _pickDate(false);
                        setSheetState(() {});
                      },
                    ),
                  ),
                ],
              ),
              getVerticalSpace(20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearFilters,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD0D0D8)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: Text('Clear',
                          style: GoogleFonts.jost(
                              color: kDark, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185FA5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: Text('Apply',
                          style: GoogleFonts.jost(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCompanyTabs(),
            Expanded(
              child: Obx(() {
                if (_ctrl.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF185FA5)),
                  );
                }
                if (_ctrl.errorMsg.value.isNotEmpty &&
                    _ctrl.orders.isEmpty) {
                  return _buildError();
                }
                if (_ctrl.orders.isEmpty) {
                  return _buildEmpty();
                }
                return _buildList();
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Orders',
                  style: GoogleFonts.jost(
                      fontSize: getTextSize(20),
                      fontWeight: FontWeight.w700,
                      color: kDark)),
              Obx(() => Text(
                    '${_ctrl.totalCount.value} total',
                    style: GoogleFonts.jost(
                        fontSize: getTextSize(12), color: kLightText),
                  )),
            ],
          ),
          Row(
            children: [
              // Add order button
              GestureDetector(
                onTap: () async {
                  final result = await Get.to(() => AddOrderPage(
                    company: _ctrl.selectedCompany.value,
                    companyName: ['', 'ESD', 'Himani', 'EP'][_ctrl.selectedCompany.value],
                  ));
                  if (result == true) _ctrl.fetchOrders(reset: true);
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF185FA5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
              // Filter button
              GestureDetector(
                onTap: _showFilterSheet,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.tune_rounded,
                      color: Color(0xFF185FA5), size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Company tabs ─────────────────────────────────────────────────────────

  Widget _buildCompanyTabs() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Obx(() => Row(
                children: _companies.map((c) {
                  final selected =
                      _ctrl.selectedCompany.value == c['id'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _ctrl.selectedCompany.value = c['id'];
                        _ctrl.fetchOrders(reset: true);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: selected
                                  ? const Color(0xFF185FA5)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          c['label'],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.jost(
                            fontSize: getTextSize(13),
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF185FA5)
                                : kLightText,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }

  // ─── List ─────────────────────────────────────────────────────────────────

  Widget _buildList() {
    return RefreshIndicator(
      color: const Color(0xFF185FA5),
      onRefresh: () => _ctrl.fetchOrders(reset: true),
      child: ListView.builder(
        controller: _scrollCtrl,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        itemCount: _ctrl.orders.length + (_ctrl.hasMore.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _ctrl.orders.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF185FA5))),
            );
          }
          final order = _ctrl.orders[index];
          return _OrderCard(order: order);
        },
      ),
    );
  }

  // ─── States ───────────────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 56, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Text('No orders found',
              style: GoogleFonts.jost(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kLightText)),
          getVerticalSpace(6),
          Text('Try adjusting your filters',
              style: GoogleFonts.jost(
                  fontSize: 13, color: Colors.grey.shade400)),
          getVerticalSpace(20),
          GestureDetector(
            onTap: () => _ctrl.fetchOrders(reset: true),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF185FA5),
                  borderRadius: BorderRadius.circular(10)),
              child: Text('Refresh',
                  style: GoogleFonts.jost(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 48, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Obx(() => Text(_ctrl.errorMsg.value,
              textAlign: TextAlign.center,
              style: GoogleFonts.jost(
                  fontSize: 14, color: kLightText))),
          getVerticalSpace(16),
          GestureDetector(
            onTap: () => _ctrl.fetchOrders(reset: true),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF185FA5),
                  borderRadius: BorderRadius.circular(10)),
              child: Text('Retry',
                  style: GoogleFonts.jost(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Order Card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          _buildCardBody(),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          ...order.deliverySlots
              .map((v) => _buildCardDeliverySchedule(v))
              .toList(),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          _buildActionRow(context),
        ],
      ),
    );
  }

  // ── Header row: order id + date + billing badge ───────────────────────────
  Widget _buildCardHeader() {
    final billingDone = order.billingStatus == 'done';
    final deliveryDone = order.deliveryDispatch[0].isDelivered;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Row(
        children: [
          // Avatar initials of customer
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFE6F1FB),
            child: Text(
              _initials(order.customerName ?? '?'),
              style: GoogleFonts.jost(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF185FA5)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName ?? 'Unknown Customer',
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kDark),
                ),
                getVerticalSpace(2),
                Text(
                  '${order.customerPhone ?? ''}'
                  '${order.customerPhone != null && order.orderDate != null ? '  ·  ' : ''}'
                  '${_shortDate(order.orderDate)}',
                  style: GoogleFonts.jost(
                      fontSize: 11, color: kLightText),
                ),
              ],
            ),
          ),
          // Billing badge
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: billingDone
                      ? const Color(0xFFEAF3DE)
                      : const Color(0xFFFCEBEB),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  billingDone ? 'Billed' : 'Unbilled',
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: billingDone
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D)),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: deliveryDone
                      ? const Color(0xFFEAF3DE)
                      : const Color(0xFFFCEBEB),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  deliveryDone ? 'Done' : 'Pending',
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: deliveryDone
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Body: order stats ─────────────────────────────────────────────────────
  Widget _buildCardBody() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _statChip(
              icon: Icons.tag,
              label: 'Order #',
              value: order.orderNo ?? '${order.id}'),
          _statChip(
              icon: Icons.inventory_2_outlined,
              label: 'Items',
              value: '${order.itemCount}'),
          _statChip(
              icon: Icons.currency_rupee,
              label: 'Total',
              value: _fmtAmount(order.grandTotal)),
          _statChip(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Balance',
              value: _fmtAmount(order.balanceDue),
              valueColor: order.balanceDue > 0
                  ? const Color(0xFFA32D2D)
                  : const Color(0xFF3B6D11)),
        ],
      ),
    );
  }
  Widget _buildCardDeliverySchedule(DeliverySlotDetail d) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _statChip(
              icon: Icons.calendar_month,
              label: 'Deliery Date',
              value: d.deliveryDate ?? ''),
          _statChip(
              icon: Icons.punch_clock_outlined,
              label: 'Deliery Time',
              value: d.slotLabel ?? ''),
        ],
      ),
    );
  }

  Widget _statChip({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 11, color: kLightText),
              const SizedBox(width: 3),
              Text(label,
                  style: GoogleFonts.jost(
                      fontSize: 9,
                      color: kLightText,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          getVerticalSpace(2),
          Text(
            value,
            style: GoogleFonts.jost(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: valueColor ?? kDark),
          ),
        ],
      ),
    );
  }

  // ── Action buttons row ────────────────────────────────────────────────────
  Widget _buildActionRow(BuildContext context) {
    final deliveryDone = order.deliveryDispatch[0].isDelivered;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _ActionBtn(
            icon: Icons.visibility_outlined,
            label: 'View',
            color: const Color(0xFF185FA5),
            bg: const Color(0xFFE6F1FB),
            onTap: () => Get.to(() => OrderDetailPage(
              orderId: order.id,
              company: order.company,
            )),
          ),
          _ActionBtn(
            icon: Icons.picture_as_pdf_outlined,
            label: 'PDF',
            color: order.orderPdfLink != null
                ? const Color(0xFF3B6D11)
                : Colors.grey.shade400,
            bg: order.orderPdfLink != null
                ? const Color(0xFFEAF3DE)
                : Colors.grey.shade100,
            onTap: () => openPdf(order.orderPdfLink, label: 'order PDF'),
          ),
          _ActionBtn(
            icon: Icons.file_present,
            label: 'Delivery Slip',
            color: order.deliverySlipLink != null
                ? const Color(0xFF534AB7)
                : Colors.grey.shade400,
            bg: order.deliverySlipLink != null
                ? const Color(0xFFEEEDFE)
                : Colors.grey.shade100,
            onTap: () => openPdf(order.deliverySlipLink, label: 'delivery slip'),
          ),
          _ActionBtn(
            icon: Icons.message_outlined,
            label: 'WhatsApp',
            color: const Color(0xFF854F0B),
            bg: const Color(0xFFFAEEDA),
            onTap: () => _showWhatsAppOptions(context, order.id),
          ),
          _ActionBtn(
            icon: Icons.edit_outlined,
            label: 'Edit',
            color: const Color(0xFF3B6D11),
            bg: const Color(0xFFEAF3DE),
            onTap: () {
              // TODO: Get.to(() => EditOrderPage(orderId: order.id, company: order.company))
            },
          ),
          if (order.isExchange)
            _ActionBtn(
              icon: Icons.swap_horiz_rounded,
              label: 'Exchange',
              color: const Color(0xFF185FA5),
              bg: const Color(0xFFE6F1FB),
              onTap: () => Get.to(() => OrderDetailPage(
                orderId: order.id,
                company: order.company,
              )),
            ),
          _ActionBtn(
            icon: Icons.local_shipping_outlined,
            label: 'Update Delivery',
            color: deliveryDone? const Color(0xFF0CC904): Colors.grey.shade400,
            bg: deliveryDone? const Color(0x95B4F173) : Colors.grey.shade100,
            onTap: () => openPdf(order.deliverySlipLink, label: 'delivery slip'),
          ),
        ],
      ),
    );
  }

  void _showWhatsAppOptions(BuildContext context, int orderId) {
    final tag = 'wa_$orderId';
    final detailCtrl = Get.put(OrderDetailController(), tag: tag);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            getVerticalSpace(10),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4)),
            ),
            getVerticalSpace(16),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined,
                  color: Color(0xFF25D366)),
              title: Text('Send Order Bill to Customer',
                  style: GoogleFonts.jost(
                      fontWeight: FontWeight.w600, color: kDark)),
              onTap: () async {
                Navigator.pop(context);
                await detailCtrl.sendOrderMessage(orderId); // ← await before delete
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping_outlined,
                  color: Color(0xFF534AB7)),
              title: Text('Send Delivery Slip to Staff',
                  style: GoogleFonts.jost(
                      fontWeight: FontWeight.w600, color: kDark)),
              onTap: () async {
                Navigator.pop(context);
                await detailCtrl.sendDeliveryMessage(orderId); // ← await before delete
              },
            ),
            getVerticalSpace(10),
          ],
        ),
      ),
    ).whenComplete(() {
      // Delay deletion slightly to let any in-flight send complete
      Future.delayed(const Duration(seconds: 3), () {
        if (Get.isRegistered<OrderDetailController>(tag: tag)) {
          Get.delete<OrderDetailController>(tag: tag);
        }
      });
    });
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _shortDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final d = DateTime.parse(raw);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return raw;
    }
  }

  String _fmtAmount(double v) {
    if (v >= 1000) {
      return '₹${(v / 1000).toStringAsFixed(1)}k';
    }
    return '₹${v.toStringAsFixed(0)}';
  }
}

// ─── Reusable action button chip ─────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.jost(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Date picker tile ─────────────────────────────────────────────────────────

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD0D0D8)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 14, color: const Color(0xFF185FA5)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.jost(
                          fontSize: 10, color: kLightText)),
                  Text(value,
                      style: GoogleFonts.jost(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kDark)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
