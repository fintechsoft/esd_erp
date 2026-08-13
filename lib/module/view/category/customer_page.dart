import 'package:esderp/module/model/add_order_form_model.dart';
import 'package:esderp/module/view/details/order_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/customer_controller.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({Key? key}) : super(key: key);

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  late final CustomerController _ctrl;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl = Get.put(CustomerController());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(
              child: Obx(() {
                // ── If a detail is loaded, show detail view ──────────
                if (_ctrl.isLoadingDetail.value) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF185FA5)));
                }
                if (_ctrl.customerDetail.value != null) {
                  return _CustomerDetailView(
                    detail: _ctrl.customerDetail.value!,
                    ctrl: _ctrl,
                    onBack: () {
                      _ctrl.customerDetail.value = null;
                      _ctrl.clearSearch();
                      _searchCtrl.clear();
                    },
                  );
                }
                // ── Search results ───────────────────────────────────
                if (_ctrl.isSearching.value) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF185FA5)));
                }
                if (_ctrl.searchQuery.value.length >= 2 &&
                    _ctrl.searchResults.isEmpty) {
                  return _buildEmpty();
                }
                if (_ctrl.searchResults.isNotEmpty) {
                  return _buildSearchResults();
                }
                return _buildIdleState();
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() => _ctrl.customerDetail.value == null
          ? FloatingActionButton.extended(
              onPressed: () => _showCustomerForm(context, null),
              backgroundColor: const Color(0xFF185FA5),
              icon: const Icon(Icons.person_add_outlined,
                  color: Colors.white),
              label: Text('New Customer',
                  style: GoogleFonts.jost(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
            )
          : const SizedBox.shrink()),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          Text('Customers',
              style: GoogleFonts.jost(
                  fontSize: getTextSize(20),
                  fontWeight: FontWeight.w700,
                  color: kDark)),
        ],
      ),
    );
  }

  // ─── Search bar ───────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: TextField(
        controller: _searchCtrl,
        style: GoogleFonts.jost(fontSize: 14, color: kDark),
        onChanged: (v) => _ctrl.search(v),
        decoration: InputDecoration(
          hintText: 'Search by name or phone…',
          hintStyle: GoogleFonts.jost(color: kLightText, fontSize: 13),
          prefixIcon:
              const Icon(Icons.search, color: Color(0xFF185FA5), size: 20),
          suffixIcon: Obx(() => _ctrl.searchQuery.value.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    _ctrl.clearSearch();
                    _ctrl.customerDetail.value = null;
                  },
                  child:
                      const Icon(Icons.close, color: Colors.grey, size: 18),
                )
              : const SizedBox.shrink()),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF185FA5), width: 1.5)),
        ),
      ),
    );
  }

  // ─── Idle state ───────────────────────────────────────────────────────────

  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_search_outlined,
              size: 56, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Text('Search for a customer',
              style: GoogleFonts.jost(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kLightText)),
          getVerticalSpace(6),
          Text('Type name or phone number',
              style: GoogleFonts.jost(
                  fontSize: 13, color: Colors.grey.shade400)),
        ],
      ),
    );
  }

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded,
              size: 48, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Text('No customer found',
              style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: kLightText)),
          getVerticalSpace(6),
          Text('"${_ctrl.searchQuery.value}"',
              style: GoogleFonts.jost(
                  fontSize: 13, color: Colors.grey.shade400)),
          getVerticalSpace(16),
          GestureDetector(
            onTap: () => _showCustomerForm(context, null),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF185FA5),
                  borderRadius: BorderRadius.circular(10)),
              child: Text('Add New Customer',
                  style: GoogleFonts.jost(
                      color: Colors.white,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Search results list ──────────────────────────────────────────────────

  Widget _buildSearchResults() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      itemCount: _ctrl.searchResults.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final c = _ctrl.searchResults[i];
        return GestureDetector(
          onTap: () => _ctrl.loadDetail(c.id),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFFE5E5EA), width: 0.5),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFE6F1FB),
                  child: Text(
                    _initials(c.name),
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
                      Text(c.name,
                          style: GoogleFonts.jost(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: kDark)),
                      getVerticalSpace(3),
                      Row(
                        children: [
                          Icon(Icons.phone_outlined,
                              size: 12, color: kLightText),
                          const SizedBox(width: 4),
                          Text(c.phone,
                              style: GoogleFonts.jost(
                                  fontSize: 12, color: kLightText)),
                          if ((c.phone2 ?? '').isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text('/ ${c.phone2}',
                                style: GoogleFonts.jost(
                                    fontSize: 12,
                                    color: kLightText)),
                          ],
                        ],
                      ),
                      if ((c.email ?? '').isNotEmpty) ...[
                        getVerticalSpace(2),
                        Row(
                          children: [
                            Icon(Icons.email_outlined,
                                size: 12, color: kLightText),
                            const SizedBox(width: 4),
                            Text(c.email!,
                                style: GoogleFonts.jost(
                                    fontSize: 12, color: kLightText)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF185FA5)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Add / Edit customer bottom sheet ────────────────────────────────────

  void _showCustomerForm(BuildContext context, CustomerOption? existing) {
    if (existing != null) {
      _ctrl.prefillForm(existing);
    } else {
      _ctrl.clearForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CustomerFormSheet(
        isEdit: existing != null,
        editId: existing?.id,
        ctrl: _ctrl,
        onSaved: (customer) {
          // After add: auto-search by phone to show result
          if (existing == null) {
            _searchCtrl.text = customer.phone;
            _ctrl.search(customer.phone);
          }
        },
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}

// ─── Customer Detail View ─────────────────────────────────────────────────────

class _CustomerDetailView extends StatelessWidget {
  final CustomerDetail detail;
  final CustomerController ctrl;
  final VoidCallback onBack;

  const _CustomerDetailView({
    required this.detail,
    required this.ctrl,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = detail.customer;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      children: [
        // Back row
        GestureDetector(
          onTap: onBack,
          child: Row(
            children: [
              const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 14, color: Color(0xFF185FA5)),
              const SizedBox(width: 4),
              Text('Back to search',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      color: const Color(0xFF185FA5),
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        getVerticalSpace(14),

        // ── Customer profile card ─────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFE6F1FB),
                      child: Text(
                        _initials(c.name),
                        style: GoogleFonts.jost(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF185FA5)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name,
                              style: GoogleFonts.jost(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: kDark)),
                          getVerticalSpace(4),
                          _contactRow(Icons.phone_outlined, c.phone,
                              context),
                          if ((c.phone2 ?? '').isNotEmpty) ...[
                            getVerticalSpace(2),
                            _contactRow(
                                Icons.phone_outlined, c.phone2!, context),
                          ],
                          if ((c.email ?? '').isNotEmpty) ...[
                            getVerticalSpace(2),
                            _contactRow(
                                Icons.email_outlined, c.email!, context),
                          ],
                          if ((c.address ?? '').isNotEmpty) ...[
                            getVerticalSpace(2),
                            _contactRow(Icons.location_on_outlined,
                                c.address!, context),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF2F2F7)),
              // ── Action buttons row ─────────────────────────────────
              IntrinsicHeight(
                child: Row(
                  children: [
                    // Edit Customer
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showEditSheet(context, c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.edit_outlined,
                                  size: 16, color: Color(0xFF185FA5)),
                              const SizedBox(width: 6),
                              Text('Edit Customer',
                                  style: GoogleFonts.jost(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF185FA5))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Divider between buttons
                    const VerticalDivider(
                        width: 1, thickness: 1, color: Color(0xFFF2F2F7)),
                    // Manage Addresses
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showAddressSheet(context, detail.customer.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 16, color: Color(0xFF534AB7)),
                              const SizedBox(width: 6),
                              Text('Addresses',
                                  style: GoogleFonts.jost(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF534AB7))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        getVerticalSpace(12),

        // ── Stats strip ───────────────────────────────────────────────
        Row(
          children: [
            Expanded(
                child: _statTile(
              icon: Icons.receipt_long_outlined,
              label: 'Total Orders',
              value: '${detail.stats.totalOrders}',
              bg: const Color(0xFFE6F1FB),
              color: const Color(0xFF185FA5),
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _statTile(
              icon: Icons.currency_rupee,
              label: 'Total Spend',
              value: _fmtAmount(detail.stats.totalSpend),
              bg: const Color(0xFFEAF3DE),
              color: const Color(0xFF3B6D11),
            )),
            const SizedBox(width: 8),
            Expanded(
                child: _statTile(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Balance Due',
              value: _fmtAmount(detail.stats.totalBalance),
              bg: detail.stats.totalBalance > 0
                  ? const Color(0xFFFCEBEB)
                  : const Color(0xFFEAF3DE),
              color: detail.stats.totalBalance > 0
                  ? const Color(0xFFA32D2D)
                  : const Color(0xFF3B6D11),
            )),
          ],
        ),
        getVerticalSpace(12),

        // ── Order history ─────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Row(
                  children: [
                    const Icon(Icons.history_rounded,
                        size: 16, color: kDark),
                    const SizedBox(width: 6),
                    Text('Order History',
                        style: GoogleFonts.jost(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kDark)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(6)),
                      child: Text('${detail.orders.length} orders',
                          style: GoogleFonts.jost(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF185FA5))),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF2F2F7)),
              if (detail.orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text('No orders yet',
                        style: GoogleFonts.jost(
                            fontSize: 14, color: kLightText)),
                  ),
                )
              else
                ...detail.orders.asMap().entries.map((entry) {
                  final i = entry.key;
                  final order = entry.value;
                  return Column(
                    children: [
                      _OrderHistoryRow(
                          order: order,
                          onTap: () => Get.to(() => OrderDetailPage(
                                orderId: order.id,
                                company: order.company,
                              ))),
                      if (i < detail.orders.length - 1)
                        const Divider(
                            height: 1, color: Color(0xFFF2F2F7)),
                    ],
                  );
                }),
            ],
          ),
        ),
        getVerticalSpace(80), // space for FAB
      ],
    );
  }

  Widget _contactRow(IconData icon, String value, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Copied!',
              style: GoogleFonts.jost(color: Colors.white)),
          backgroundColor: const Color(0xFF185FA5),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
        ));
      },
      child: Row(
        children: [
          Icon(icon, size: 13, color: kLightText),
          const SizedBox(width: 5),
          Expanded(
              child: Text(value,
                  style: GoogleFonts.jost(
                      fontSize: 13, color: kLightText))),
        ],
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String label,
    required String value,
    required Color bg,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          getVerticalSpace(6),
          Text(value,
              style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: color)),
          getVerticalSpace(2),
          Text(label,
              style: GoogleFonts.jost(
                  fontSize: 10,
                  color: color.withOpacity(0.7),
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, CustomerOption c) {
    ctrl.prefillForm(c);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CustomerFormSheet(
        isEdit: true,
        editId: c.id,
        ctrl: ctrl,
        onSaved: (_) {},
      ),
    );
  }
  void _showAddressSheet(BuildContext context, int customerId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddressManagerSheet(
        customerId: customerId,
        ctrl: ctrl,
        existingAddresses: detail.addresses,
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _fmtAmount(double v) {
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000)   return '₹${(v / 1000).toStringAsFixed(1)}k';
    return '₹${v.toStringAsFixed(0)}';
  }
}

// ─── Order history row ────────────────────────────────────────────────────────

class _OrderHistoryRow extends StatelessWidget {
  final CustomerOrderSummary order;
  final VoidCallback onTap;

  const _OrderHistoryRow({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final billed = order.billingStatus == 'done';
    final balanced = order.balanceDue <= 0;

    // Company colour
    final companyColor = switch (order.company) {
      2 => const Color(0xFF854F0B),
      3 => const Color(0xFF534AB7),
      _ => const Color(0xFF185FA5),
    };
    final companyBg = switch (order.company) {
      2 => const Color(0xFFFAEEDA),
      3 => const Color(0xFFEEEDFE),
      _ => const Color(0xFFE6F1FB),
    };

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            // Company badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                  color: companyBg,
                  borderRadius: BorderRadius.circular(8)),
              child: Text(order.companyName,
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: companyColor)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Order #${order.orderNo ?? order.id}',
                        style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kDark),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: billed
                              ? const Color(0xFFEAF3DE)
                              : const Color(0xFFFCEBEB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          billed ? 'Billed' : 'Unbilled',
                          style: GoogleFonts.jost(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: billed
                                  ? const Color(0xFF3B6D11)
                                  : const Color(0xFFA32D2D)),
                        ),
                      ),
                    ],
                  ),
                  getVerticalSpace(2),
                  Text(
                    '${_fmtDate(order.orderDate)}  ·  ${order.itemCount} item${order.itemCount != 1 ? 's' : ''}',
                    style: GoogleFonts.jost(
                        fontSize: 11, color: kLightText),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${_fmtNum(order.grandTotal)}',
                  style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: kDark),
                ),
                getVerticalSpace(2),
                Text(
                  balanced
                      ? 'Cleared'
                      : 'Due: ₹${_fmtNum(order.balanceDue)}',
                  style: GoogleFonts.jost(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: balanced
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D)),
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: Color(0xFF185FA5)),
          ],
        ),
      ),
    );
  }

  String _fmtDate(String? raw) {
    if (raw == null) return '';
    try {
      final d = DateTime.parse(raw);
      const m = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${d.day} ${m[d.month]} ${d.year}';
    } catch (_) {
      return raw;
    }
  }

  String _fmtNum(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(0);
  }
}

// ─── Add / Edit customer bottom sheet ────────────────────────────────────────

class _CustomerFormSheet extends StatelessWidget {
  final bool isEdit;
  final int? editId;
  final CustomerController ctrl;
  final void Function(CustomerOption) onSaved;

  const _CustomerFormSheet({
    required this.isEdit,
    this.editId,
    required this.ctrl,
    required this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEdit ? 'Edit Customer' : 'New Customer',
                  style: GoogleFonts.jost(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: kDark),
                ),
                GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.grey)),
              ],
            ),
            getVerticalSpace(18),
            _field('Full Name *', ctrl.nameCtrl, 'Enter customer name'),
            getVerticalSpace(12),
            _field('Phone *', ctrl.phoneCtrl, 'Primary phone',
                type: TextInputType.phone),
            getVerticalSpace(12),
            _field('Alt. Phone', ctrl.phone2Ctrl, 'Secondary phone',
                type: TextInputType.phone),
            getVerticalSpace(12),
            _field('Email', ctrl.emailCtrl, 'Email address',
                type: TextInputType.emailAddress),
            getVerticalSpace(12),
            _field('GST', ctrl.addressCtrl, 'GST (Optional)',
                maxLines: 1),
            getVerticalSpace(20),
            Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: ctrl.isSaving.value
                        ? null
                        : () async {
                            CustomerOption? result;
                            if (isEdit && editId != null) {
                              result = await ctrl.editCustomer(editId!);
                            } else {
                              result = await ctrl.addCustomer();
                            }
                            if (result != null) {
                              Navigator.pop(context);
                              onSaved(result);
                              Get.snackbar(
                                isEdit
                                    ? 'Customer Updated'
                                    : 'Customer Added',
                                '${result.name} has been ${isEdit ? 'updated' : 'saved'} successfully.',
                                backgroundColor:
                                    const Color(0xFFEAF3DE),
                                colorText: const Color(0xFF3B6D11),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF185FA5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: ctrl.isSaving.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text(
                            isEdit ? 'Save Changes' : 'Add Customer',
                            style: GoogleFonts.jost(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    String hint, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kLightText)),
        getVerticalSpace(6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          style: GoogleFonts.jost(fontSize: 14, color: kDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                GoogleFonts.jost(color: kLightText, fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFFD0D0D8))),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFFD0D0D8))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFF185FA5))),
          ),
        ),
      ],
    );
  }
}
// ─── Address Manager Sheet ────────────────────────────────────────────────────

class _AddressManagerSheet extends StatefulWidget {
  final int customerId;
  final CustomerController ctrl;
  final Map<String, List<AddressOption>> existingAddresses;

  const _AddressManagerSheet({
    required this.customerId,
    required this.ctrl,
    required this.existingAddresses,
  });

  @override
  State<_AddressManagerSheet> createState() => _AddressManagerSheetState();
}

class _AddressManagerSheetState extends State<_AddressManagerSheet> {
  // Form state
  Set<String> _selectedTypes = {'billing'};
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _stateCtrl   = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  bool _showForm = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  void _clearForm() {
    _addressCtrl.clear();
    _cityCtrl.clear();
    _stateCtrl.clear();
    _pincodeCtrl.clear();
    _selectedTypes = {'billing'};
    _showForm = false;
  }

  Future<void> _saveAddress() async {
    if (_addressCtrl.text.trim().isEmpty ||
        _cityCtrl.text.trim().isEmpty ||
        _stateCtrl.text.trim().isEmpty ||
        _pincodeCtrl.text.trim().isEmpty) {
      Get.snackbar('Error', 'All address fields are required.',
          backgroundColor: const Color(0xFFFCEBEB),
          colorText: const Color(0xFFA32D2D));
      return;
    }

 _selectedTypes.forEach((v) {
   print(v);
 });

    final saved = await widget.ctrl.addAddress(
      customerId: widget.customerId,
      addressTypes: _selectedTypes.toList(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
    );

    setState(() => _isSaving = false);

    if (saved) {
      setState(() => _clearForm());
      // Reload customer detail to reflect new address
      await widget.ctrl.loadDetail(widget.customerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4)),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 18, color: Color(0xFF534AB7)),
                const SizedBox(width: 8),
                Text('Manage Addresses',
                    style: GoogleFonts.jost(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kDark)),
                const Spacer(),
                if (!_showForm)
                  GestureDetector(
                    onTap: () => setState(() => _showForm = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: const Color(0xFF534AB7),
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.add, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text('Add',
                              style: GoogleFonts.jost(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 16, color: Color(0xFFF2F2F7)),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                // ── Add form ──────────────────────────────────────────
                if (_showForm) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F4FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD8D5F5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('New Address',
                            style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF534AB7))),
                        getVerticalSpace(12),
                        // Type selector
                        Row(
                          children: ['billing', 'delivery', 'installation']
                              .map((type) => Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (_selectedTypes.contains(type)) {
                                    _selectedTypes.remove(type);
                                  } else {
                                    _selectedTypes.add(type);
                                  }

                                  if (_selectedTypes.isEmpty) {
                                    _selectedTypes.add('billing');
                                  }
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.only(
                                    right: type != 'installation' ? 6 : 0),
                                padding:
                                const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: _selectedTypes.contains(type)
                                      ? const Color(0xFF534AB7)
                                      : const Color(0xFFEEEDFE),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  type[0].toUpperCase() + type.substring(1),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.jost(
                                    color: _selectedTypes.contains(type)
                                        ? Colors.white
                                        : const Color(0xFF534AB7),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ))
                              .toList(),
                        ),
                        getVerticalSpace(12),
                        _formField('Address *', _addressCtrl,
                            'Street / Area', maxLines: 3),
                        getVerticalSpace(8),
                        Row(
                          children: [
                            Expanded(
                                child: _formField(
                                    'City *', _cityCtrl, 'City')),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _formField(
                                    'State *', _stateCtrl, 'State')),
                          ],
                        ),
                        getVerticalSpace(8),
                        _formField('Pincode *', _pincodeCtrl, '6-digit pincode',
                            type: TextInputType.number,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ]),
                        getVerticalSpace(14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    setState(() => _clearForm()),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Color(0xFFD0D0D8)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(8)),
                                ),
                                child: Text('Cancel',
                                    style: GoogleFonts.jost(
                                        color: kDark,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed:
                                _isSaving ? null : _saveAddress,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFF534AB7),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(8)),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                    width: 18, height: 18,
                                    child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2))
                                    : Text('Save Address',
                                    style: GoogleFonts.jost(
                                        color: Colors.white,
                                        fontWeight:
                                        FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  getVerticalSpace(16),
                ],

                // ── Existing addresses ─────────────────────────────────
                _addressSection('Billing', Icons.receipt_outlined,
                    const Color(0xFF185FA5), const Color(0xFFE6F1FB),
                    widget.existingAddresses['billing'] ?? []),
                _addressSection('Delivery', Icons.local_shipping_outlined,
                    const Color(0xFF3B6D11), const Color(0xFFEAF3DE),
                    widget.existingAddresses['delivery'] ?? []),
                _addressSection('Installation', Icons.build_outlined,
                    const Color(0xFF534AB7), const Color(0xFFEEEDFE),
                    widget.existingAddresses['installation'] ?? []),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressSection(String label, IconData icon, Color color,
      Color bg, List<AddressOption> items) {   // ← was List<CustomerAddress>
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ... header row unchanged ...
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16, left: 4),
            child: Text('No $label address saved.',
                style: GoogleFonts.jost(fontSize: 12, color: kLightText)),
          )
        else
          ...items.map((addr) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.2), width: 0.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(addr.fullAddress,  // ← AddressOption has fullAddress
                      style: GoogleFonts.jost(fontSize: 12, color: kDark)),
                ),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: addr.fullAddress));
                    Get.snackbar('Copied', 'Address copied.',
                        duration: const Duration(seconds: 1),
                        backgroundColor: const Color(0xFFEAF3DE),
                        colorText: const Color(0xFF3B6D11));
                  },
                  child: Icon(Icons.copy_outlined,
                      size: 14, color: color.withOpacity(0.6)),
                ),
              ],
            ),
          )),
        getVerticalSpace(8),
      ],
    );
  }

  Widget _formField(
      String label,
      TextEditingController ctrl,
      String hint, {
        TextInputType type = TextInputType.text,
        int maxLines = 1,
        List<TextInputFormatter>? formatters,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: kLightText)),
        getVerticalSpace(4),
        TextField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          inputFormatters: formatters,
          style: GoogleFonts.jost(fontSize: 13, color: kDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
            GoogleFonts.jost(color: kLightText, fontSize: 12),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                const BorderSide(color: Color(0xFFD0D0D8))),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                const BorderSide(color: Color(0xFFD0D0D8))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                const BorderSide(color: Color(0xFF534AB7))),
          ),
        ),
      ],
    );
  }
}
// ── helpers
String _initials(String name) {
  final parts = name.trim().split(' ');
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
}
