import 'package:esderp/utils/helper/pdf_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/order_detail_controller.dart';
import 'package:esderp/module/model/order_detail_model.dart';

class OrderDetailPage extends StatefulWidget {
  final int orderId;
  final int company;

  const OrderDetailPage({
    Key? key,
    required this.orderId,
    required this.company,
  }) : super(key: key);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late final OrderDetailController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.put(OrderDetailController());
    _ctrl.fetchDetail(widget.company, widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Obx(() {
                if (_ctrl.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF185FA5)),
                  );
                }
                if (_ctrl.errorMsg.value.isNotEmpty) {
                  return _buildError();
                }
                if (_ctrl.order.value == null) {
                  return const SizedBox.shrink();
                }
                return _buildBody(_ctrl.order.value!);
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
      padding: const EdgeInsets.fromLTRB(4, 10, 16, 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: kDark,
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Obx(() {
              final o = _ctrl.order.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o != null ? 'Order #${o.orderNo ?? o.id}' : 'Order Detail',
                    style: GoogleFonts.jost(
                      fontSize: getTextSize(18),
                      fontWeight: FontWeight.w700,
                      color: kDark,
                    ),
                  ),
                  if (o != null)
                    Text(
                      o.companyName,
                      style: GoogleFonts.jost(
                          fontSize: getTextSize(12), color: kLightText),
                    ),
                ],
              );
            }),
          ),
          // Action buttons top-right
          Obx(() {
            final o = _ctrl.order.value;
            if (o == null) return const SizedBox.shrink();
            return Row(
              children: [
                _headerIconBtn(
                  icon: Icons.picture_as_pdf_outlined,
                  color: o.orderPdfLink != null
                      ? const Color(0xFF3B6D11)
                      : Colors.grey.shade400,
                  bg: o.orderPdfLink != null
                      ? const Color(0xFFEAF3DE)
                      : Colors.grey.shade100,
                  tooltip: o.orderPdfLink != null ? 'PDF' : 'PDF not generated yet',
                  onTap: () => openPdf(o.orderPdfLink, label: 'order PDF'),
                ),
                const SizedBox(width: 6),
                _headerIconBtn(
                  icon: Icons.local_shipping_outlined,
                  color: o.deliverySlipLink != null
                      ? const Color(0xFF534AB7)
                      : Colors.grey.shade400,
                  bg: o.deliverySlipLink != null
                      ? const Color(0xFFEEEDFE)
                      : Colors.grey.shade100,
                  tooltip: o.deliverySlipLink != null
                      ? 'Delivery Slip'
                      : 'Delivery slip not generated yet',
                  onTap: () => openPdf(o.deliverySlipLink, label: 'delivery slip'),
                ),
                const SizedBox(width: 6),
                _headerIconBtn(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF185FA5),
                  bg: const Color(0xFFE6F1FB),
                  tooltip: 'Edit',
                  onTap: () {
                    // TODO: Get.to(() => EditOrderPage(orderId: o.id, company: o.company))
                  },
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _headerIconBtn({
    required IconData icon,
    required Color color,
    required Color bg,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }

  // ─── Body ─────────────────────────────────────────────────────────────────

  Widget _buildBody(OrderDetailModel o) {
    return RefreshIndicator(
      color: const Color(0xFF185FA5),
      onRefresh: () => _ctrl.fetchDetail(widget.company, widget.orderId),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        children: [
          _buildStatusBanner(o),
          getVerticalSpace(12),
          _buildOrderInfoCard(o),
          getVerticalSpace(12),
          _buildCustomerCard(o),
          getVerticalSpace(12),
          _buildAddressCard(o),
          if (o.deliveryDate != null || o.deliverySlots.isNotEmpty) ...[
            getVerticalSpace(12),
            _buildDeliveryCard(o),
          ],
          getVerticalSpace(12),
          _buildQuickActionsCard(o),   // ← add this line
          getVerticalSpace(12),
          _buildItemsCard(o),
          if (o.isExchange && o.exchangeItems.isNotEmpty) ...[
            getVerticalSpace(12),
            _buildExchangeCard(o),
          ],
          getVerticalSpace(12),
          _buildTotalsCard(o),
          getVerticalSpace(12),
          _buildPaymentsCard(o),
          if ((o.notes ?? '').isNotEmpty) ...[
            getVerticalSpace(12),
            _buildNotesCard(o),
          ],
          getVerticalSpace(20),
          _buildWhatsAppBtn(o),
          getVerticalSpace(20),
        ],
      ),
    );
  }

  // ─── Status banner ────────────────────────────────────────────────────────

  Widget _buildStatusBanner(OrderDetailModel o) {
    final billed = o.billingStatus == 'done';
    final balanced = o.balanceDue <= 0;

    return Row(
      children: [
        Expanded(
          child: _badgeTile(
            label: 'Billing',
            value: billed ? 'Billed' : 'Unbilled',
            color: billed ? const Color(0xFF3B6D11) : const Color(0xFFA32D2D),
            bg: billed ? const Color(0xFFEAF3DE) : const Color(0xFFFCEBEB),
            icon: billed ? Icons.check_circle_outline : Icons.radio_button_unchecked,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _badgeTile(
            label: 'Balance',
            value: balanced ? 'Cleared' : '₹${_fmt(o.balanceDue)} due',
            color: balanced ? const Color(0xFF3B6D11) : const Color(0xFFA32D2D),
            bg: balanced ? const Color(0xFFEAF3DE) : const Color(0xFFFCEBEB),
            icon: balanced ? Icons.check_circle_outline : Icons.warning_amber_rounded,
          ),
        ),
        if (o.isExchange) ...[
          const SizedBox(width: 8),
          Expanded(
            child: _badgeTile(
              label: 'Exchange',
              value: 'Yes',
              color: const Color(0xFF534AB7),
              bg: const Color(0xFFEEEDFE),
              icon: Icons.swap_horiz_rounded,
            ),
          ),
        ],
      ],
    );
  }

  Widget _badgeTile({
    required String label,
    required String value,
    required Color color,
    required Color bg,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.jost(
                        fontSize: 10, color: color.withOpacity(0.7))),
                Text(value,
                    style: GoogleFonts.jost(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Order info ───────────────────────────────────────────────────────────

  Widget _buildOrderInfoCard(OrderDetailModel o) {
    return _card(
      title: 'Order Info',
      icon: Icons.receipt_long_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _infoTile('Order No.', '#${o.orderNo ?? o.id}')),
              Expanded(child: _infoTile('Ref No.', o.orderRef ?? '-')),
            ],
          ),
          getVerticalSpace(10),
          Row(
            children: [
              Expanded(child: _infoTile('Order Date', _fmtDate(o.orderDate))),
              Expanded(child: _infoTile('Created By', o.createdBy ?? '-')),
            ],
          ),
          if ((o.finalStaffName ?? '').isNotEmpty) ...[
            getVerticalSpace(10),
            _infoTile('Final Staff', o.finalStaffName!),
          ],
          if ((o.installationStaffName ?? '').isNotEmpty) ...[
            getVerticalSpace(10),
            _infoTile('Installation Staff', o.installationStaffName!),
          ],
        ],
      ),
    );
  }

  // ─── Customer ─────────────────────────────────────────────────────────────

  Widget _buildCustomerCard(OrderDetailModel o) {
    return _card(
      title: 'Customer',
      icon: Icons.person_outline_rounded,
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE6F1FB),
            child: Text(
              _initials(o.customerName ?? '?'),
              style: GoogleFonts.jost(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF185FA5)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  o.customerName ?? 'Unknown',
                  style: GoogleFonts.jost(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kDark),
                ),
                if ((o.customerPhone ?? '').isNotEmpty) ...[
                  getVerticalSpace(3),
                  GestureDetector(
                    onTap: () => _copyToClipboard(o.customerPhone!),
                    child: Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 13, color: kLightText),
                        const SizedBox(width: 4),
                        Text(o.customerPhone!,
                            style: GoogleFonts.jost(
                                fontSize: 13, color: kLightText)),
                      ],
                    ),
                  ),
                ],
                if ((o.customerPhone2 ?? '').isNotEmpty) ...[
                  getVerticalSpace(2),
                  GestureDetector(
                    onTap: () => _copyToClipboard(o.customerPhone2!),
                    child: Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 13, color: kLightText),
                        const SizedBox(width: 4),
                        Text(o.customerPhone2!,
                            style: GoogleFonts.jost(
                                fontSize: 13, color: kLightText)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Addresses ────────────────────────────────────────────────────────────

  Widget _buildAddressCard(OrderDetailModel o) {
    return _card(
      title: 'Addresses',
      icon: Icons.location_on_outlined,
      child: Column(
        children: [
          _addressRow('Billing', o.billingAdd),
          const Divider(height: 20, color: Color(0xFFF2F2F7)),
          _addressRow('Shipping', o.shippingAdd),
          const Divider(height: 20, color: Color(0xFFF2F2F7)),
          _addressRow('Installation', o.installationAdd),
        ],
      ),
    );
  }

  Widget _addressRow(String label, String? address) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 90,
          child: Text(
            label,
            style: GoogleFonts.jost(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kLightText),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => _copyToClipboard(address ?? ''),
            child: Text(
              address ?? '-',
              style: GoogleFonts.jost(fontSize: 13, color: kDark, height: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Delivery schedule ────────────────────────────────────────────────────

  Widget _buildDeliveryCard(OrderDetailModel o) {
    return _card(
      title: 'Delivery Schedule',
      icon: Icons.calendar_today_outlined,
      accentColor: const Color(0xFF185FA5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (o.deliveryDate != null)
            Row(
              children: [
                const Icon(Icons.event_outlined,
                    size: 16, color: Color(0xFF185FA5)),
                const SizedBox(width: 6),
                Text(
                  _fmtDate(o.deliveryDate),
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kDark),
                ),
              ],
            ),
          if ((o.deliveryInst ?? '').isNotEmpty) ...[
            getVerticalSpace(8),
            Text('Instructions:',
                style: GoogleFonts.jost(
                    fontSize: 11,
                    color: kLightText,
                    fontWeight: FontWeight.w600)),
            getVerticalSpace(2),
            Text(o.deliveryInst!,
                style: GoogleFonts.jost(fontSize: 13, color: kDark)),
          ],
          if (o.deliverySlots.isNotEmpty) ...[
            getVerticalSpace(10),
            Text('Time Slots:',
                style: GoogleFonts.jost(
                    fontSize: 11,
                    color: kLightText,
                    fontWeight: FontWeight.w600)),
            getVerticalSpace(6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: o.deliverySlots
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          s.slotLabel ?? 'Slot ${s.slotId}',
                          style: GoogleFonts.jost(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF185FA5)),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Product items ────────────────────────────────────────────────────────

  Widget _buildItemsCard(OrderDetailModel o) {
    return _card(
      title: 'Product Items',
      icon: Icons.inventory_2_outlined,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F1FB),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${o.items.length} item${o.items.length != 1 ? 's' : ''}',
          style: GoogleFonts.jost(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF185FA5)),
        ),
      ),
      child: Column(
        children: [
          // Table header
          Row(
            children: [
              Expanded(
                  flex: 5,
                  child: _tableHeader('Product')),
              Expanded(
                  flex: 2,
                  child: _tableHeader('S/N', center: true)),
              Expanded(
                  flex: 2,
                  child: _tableHeader('Price', right: true)),
            ],
          ),
          const Divider(height: 10, color: Color(0xFFF2F2F7)),
          ...o.items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName ?? 'Product ${item.productId}',
                              style: GoogleFonts.jost(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: kDark),
                            ),
                            if ((item.productCode ?? '').isNotEmpty)
                              Text(item.productCode!,
                                  style: GoogleFonts.jost(
                                      fontSize: 11, color: kLightText)),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAEEDA),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              item.slNo ?? '-',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.jost(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF854F0B)),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '₹${_fmt(item.price)}',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: kDark),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < o.items.length - 1)
                  const Divider(height: 1, color: Color(0xFFF2F2F7)),
              ],
            );
          }),
          const Divider(height: 14, color: Color(0xFFF2F2F7)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sub Total',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kLightText)),
              Text('₹${_fmt(o.subTotalBeforeExchange)}',
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kDark)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Exchange items ───────────────────────────────────────────────────────

  Widget _buildExchangeCard(OrderDetailModel o) {
    return _card(
      title: 'Exchange Products',
      icon: Icons.swap_horiz_rounded,
      accentColor: const Color(0xFF534AB7),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 5, child: _tableHeader('Product')),
              Expanded(flex: 2, child: _tableHeader('Qty', center: true)),
              Expanded(flex: 2, child: _tableHeader('Price', right: true)),
              Expanded(flex: 2, child: _tableHeader('Total', right: true)),
            ],
          ),
          const Divider(height: 10, color: Color(0xFFF2F2F7)),
          ...o.exchangeItems.asMap().entries.map((entry) {
            final i = entry.key;
            final ex = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          ex.productName ?? 'Product',
                          style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: kDark),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('${ex.qty}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.jost(
                                fontSize: 13, color: kDark)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('₹${_fmt(ex.price)}',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.jost(
                                fontSize: 13, color: kDark)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('₹${_fmt(ex.total)}',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kDark)),
                      ),
                    ],
                  ),
                ),
                if (i < o.exchangeItems.length - 1)
                  const Divider(height: 1, color: Color(0xFFF2F2F7)),
              ],
            );
          }),
          const Divider(height: 14, color: Color(0xFFF2F2F7)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Exchange Sub Total',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kLightText)),
              Text('₹${_fmt(o.exchangeSubtotal)}',
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF534AB7))),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Totals ───────────────────────────────────────────────────────────────

  Widget _buildTotalsCard(OrderDetailModel o) {
    return _card(
      title: 'Order Summary',
      icon: Icons.calculate_outlined,
      child: Column(
        children: [
          _totalRow('Sub Total (Items)', o.subTotalBeforeExchange),
          if (o.isExchange) ...[
            getVerticalSpace(8),
            _totalRow('(−) Exchange', o.exchangeSubtotal,
                color: const Color(0xFF534AB7)),
            getVerticalSpace(8),
            _totalRow('Sub Total after Exchange', o.subTotalAfterExchange),
          ],
          if (o.discount > 0) ...[
            getVerticalSpace(8),
            _totalRow('(−) Discount', o.discount,
                color: const Color(0xFF854F0B)),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Color(0xFFE5E5EA)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grand Total',
                  style: GoogleFonts.jost(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kDark)),
              Text('₹${_fmt(o.grandTotal)}',
                  style: GoogleFonts.jost(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF185FA5))),
            ],
          ),
          getVerticalSpace(8),
          _totalRow('Total Paid', o.totalPaid,
              color: const Color(0xFF3B6D11)),
          getVerticalSpace(6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: o.balanceDue <= 0
                  ? const Color(0xFFEAF3DE)
                  : const Color(0xFFFCEBEB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  o.balanceDue <= 0 ? 'Payment Cleared ✓' : 'Balance Due',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: o.balanceDue <= 0
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D)),
                ),
                Text(
                  o.balanceDue <= 0
                      ? '₹0'
                      : '₹${_fmt(o.balanceDue)}',
                  style: GoogleFonts.jost(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: o.balanceDue <= 0
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, double amount, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.jost(fontSize: 13, color: kLightText)),
        Text('₹${_fmt(amount)}',
            style: GoogleFonts.jost(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color ?? kDark)),
      ],
    );
  }

  // ─── Payments ─────────────────────────────────────────────────────────────

  Widget _buildPaymentsCard(OrderDetailModel o) {
    return _card(
      title: 'Payment Details',
      icon: Icons.account_balance_wallet_outlined,
      child: Column(
        children: [
          ...o.payments.asMap().entries.map((entry) {
            final i = entry.key;
            final pay = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF185FA5)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pay.modeName ?? 'Payment ${i + 1}',
                              style: GoogleFonts.jost(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: kDark),
                            ),
                            if ((pay.details ?? '').isNotEmpty)
                              Text(
                                pay.details!,
                                style: GoogleFonts.jost(
                                    fontSize: 11, color: kLightText),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${_fmt(pay.amount)}',
                        style: GoogleFonts.jost(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF3B6D11)),
                      ),
                    ],
                  ),
                ),
                if (i < o.payments.length - 1)
                  const Divider(height: 1, color: Color(0xFFF2F2F7)),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ─── Notes ────────────────────────────────────────────────────────────────

  Widget _buildNotesCard(OrderDetailModel o) {
    return _card(
      title: 'Notes',
      icon: Icons.notes_rounded,
      child: Text(
        o.notes!,
        style: GoogleFonts.jost(fontSize: 13, color: kDark, height: 1.5),
      ),
    );
  }


  // ─── Error state ──────────────────────────────────────────────────────────

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Obx(() => Text(_ctrl.errorMsg.value,
              textAlign: TextAlign.center,
              style: GoogleFonts.jost(fontSize: 14, color: kLightText))),
          getVerticalSpace(16),
          GestureDetector(
            onTap: () => _ctrl.fetchDetail(widget.company, widget.orderId),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF185FA5),
                  borderRadius: BorderRadius.circular(10)),
              child: Text('Retry',
                  style: GoogleFonts.jost(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shared card shell ────────────────────────────────────────────────────

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
    Color? accentColor,
    Widget? trailing,
  }) {
    final color = accentColor ?? kDark;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color),
                ),
                const Spacer(),
                if (trailing != null) trailing,
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: child,
          ),
        ],
      ),
    );
  }

  // ─── Table header helper ──────────────────────────────────────────────────

  Widget _tableHeader(String label,
      {bool center = false, bool right = false}) {
    return Text(
      label,
      textAlign: center
          ? TextAlign.center
          : right
              ? TextAlign.right
              : TextAlign.left,
      style: GoogleFonts.jost(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: kLightText,
          letterSpacing: 0.3),
    );
  }

  // ─── Info tile ────────────────────────────────────────────────────────────

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.jost(fontSize: 11, color: kLightText)),
        getVerticalSpace(2),
        Text(value,
            style: GoogleFonts.jost(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: kDark)),
      ],
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final d = DateTime.parse(raw);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${d.day} ${months[d.month]} ${d.year}';
    } catch (_) {
      return raw;
    }
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied!',
            style: GoogleFonts.jost(color: Colors.white)),
        backgroundColor: const Color(0xFF185FA5),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildWhatsAppBtn(OrderDetailModel o) {
    return Obx(() => GestureDetector(
      onTap: _ctrl.isSendingMessage.value
          ? null
          : () => _showWhatsAppOptions(o.id),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF25D366),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_ctrl.isSendingMessage.value)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            else ...[
              const Icon(Icons.message_outlined,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Send WhatsApp Message',
                style: GoogleFonts.jost(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ],
        ),
      ),
    ));
  }

  void _showWhatsAppOptions(int orderId) {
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
              onTap: () {
                Navigator.pop(context);
                _ctrl.sendOrderMessage(orderId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping_outlined,
                  color: Color(0xFF534AB7)),
              title: Text('Send Delivery Slip to Staff',
                  style: GoogleFonts.jost(
                      fontWeight: FontWeight.w600, color: kDark)),
              onTap: () {
                Navigator.pop(context);
                _ctrl.sendDeliveryMessage(orderId);
              },
            ),
            getVerticalSpace(10),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard(OrderDetailModel o) {
    return _card(
      title: 'Quick Actions',
      icon: Icons.bolt_outlined,
      child: Column(
        children: [
          if (o.billingStatus != 'done')
            _quickActionBtn(
              icon: Icons.receipt_outlined,
              label: 'Mark Billing Done',
              color: const Color(0xFF3B6D11),
              bg: const Color(0xFFEAF3DE),
              onTap: () => _showBillingDialog(o.id),
            ),
          getVerticalSpace(8),
          _quickActionBtn(
            icon: Icons.engineering_outlined,
            label: o.installationStaffName != null
                ? 'Reassign Installation Staff'
                : 'Assign Installation Staff',
            color: const Color(0xFF185FA5),
            bg: const Color(0xFFE6F1FB),
            onTap: () => _showStaffPicker(o.id, o.company),
          ),
        ],
      ),
    );
  }

  Widget _quickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(label,
                style: GoogleFonts.jost(
                    fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }

  void _showBillingDialog(int orderId) {
    final billCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('Enter Bill Number',
            style: GoogleFonts.jost(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: billCtrl,
          autofocus: true,
          style: GoogleFonts.jost(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'e.g. INV-1234',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.jost(color: kLightText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B6D11)),
            onPressed: () async {
              if (billCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              final ok = await _ctrl.updateBilling(orderId, billCtrl.text.trim());
              if (ok) _ctrl.fetchDetail(widget.company, widget.orderId);
            },
            child: Text('Save', style: GoogleFonts.jost(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showStaffPicker(int orderId, int company) async {
    await _ctrl.loadStaffList(company);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _StaffSearchSheet(
        staff: _ctrl.staffList,
        onSelected: (staff) async {
          Navigator.pop(context);
          final ok = await _ctrl.assignInstallationStaff(orderId, staff.id);
          if (ok) _ctrl.fetchDetail(widget.company, widget.orderId);
        },
      ),
    );
  }

}


class _StaffSearchSheet extends StatefulWidget {
  final List<StaffPickOption> staff;
  final void Function(StaffPickOption) onSelected;

  const _StaffSearchSheet({required this.staff, required this.onSelected});

  @override
  State<_StaffSearchSheet> createState() => _StaffSearchSheetState();
}

class _StaffSearchSheetState extends State<_StaffSearchSheet> {
  String _query = '';
  late List<StaffPickOption> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.staff;
  }

  void _onSearch(String q) {
    setState(() {
      _query = q;
      _filtered = q.isEmpty
          ? widget.staff
          : widget.staff
          .where((s) => s.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              autofocus: true,
              onChanged: _onSearch,
              style: GoogleFonts.jost(fontSize: 14, color: kDark),
              decoration: InputDecoration(
                hintText: 'Search staff…',
                hintStyle: GoogleFonts.jost(color: kLightText, fontSize: 13),
                prefixIcon: const Icon(Icons.search,
                    color: Color(0xFF185FA5), size: 20),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD0D0D8))),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD0D0D8))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF185FA5))),
              ),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                child: Text('No staff found for "$_query"',
                    style: GoogleFonts.jost(
                        color: kLightText, fontSize: 14)))
                : ListView.separated(
              controller: ctrl,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              itemCount: _filtered.length,
              separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Color(0xFFF2F2F7)),
              itemBuilder: (_, i) {
                final s = _filtered[i];
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  title: Text(s.displayLabel,
                      style:
                      GoogleFonts.jost(fontSize: 13, color: kDark)),
                  onTap: () => widget.onSelected(s),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}