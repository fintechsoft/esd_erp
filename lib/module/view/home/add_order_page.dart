import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/add_order_controller.dart';
import 'package:esderp/module/model/add_order_form_model.dart';

class AddOrderPage extends StatefulWidget {
  final int company;
  final String companyName;

  const AddOrderPage({
    Key? key,
    required this.company,
    this.companyName = 'ESD',
  }) : super(key: key);

  @override
  State<AddOrderPage> createState() => _AddOrderPageState();
}

class _AddOrderPageState extends State<AddOrderPage> {
  late final AddOrderController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.put(AddOrderController(company: widget.company));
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
                if (_ctrl.isLoadingFormData.value) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF185FA5)));
                }
                if (_ctrl.formError.value.isNotEmpty &&
                    _ctrl.formData.value == null) {
                  return _buildLoadError();
                }
                return _buildForm();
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.companyName} — New Order',
                style: GoogleFonts.jost(
                    fontSize: getTextSize(18),
                    fontWeight: FontWeight.w700,
                    color: kDark),
              ),
              Obx(() {
                final fd = _ctrl.formData.value;
                if (fd == null) return const SizedBox.shrink();
                return Text(
                  'Order #${fd.nextOrderNo}  ·  ${_todayLabel()}',
                  style: GoogleFonts.jost(
                      fontSize: getTextSize(12), color: kLightText),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Full scrollable form ─────────────────────────────────────────────────

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      children: [
        _sectionCard(
          title: 'Order Details',
          icon: Icons.receipt_long_outlined,
          child: _buildOrderDetailsSection(),
        ),
        getVerticalSpace(12),
        _sectionCard(
          title: 'Addresses',
          icon: Icons.location_on_outlined,
          child: _buildAddressSection(),
        ),
        getVerticalSpace(12),
        _sectionCard(
          title: 'Delivery Schedule',
          icon: Icons.calendar_today_outlined,
          accentColor: const Color(0xFF185FA5),
          child: _buildDeliveryScheduleSection(),
        ),
        getVerticalSpace(12),
        _buildProductsCard(),
        getVerticalSpace(12),
        _buildExchangeCard(),
        getVerticalSpace(12),
        _buildTotalsCard(),
        getVerticalSpace(12),
        _buildPaymentsCard(),
        getVerticalSpace(12),
        _sectionCard(
          title: 'Other Details',
          icon: Icons.info_outline_rounded,
          child: _buildOtherDetailsSection(),
        ),
        getVerticalSpace(20),
        _buildSubmitRow(),
        getVerticalSpace(30),
      ],
    );
  }

  // ─── Section 1: Order Details (customer + notes) ──────────────────────────

  Widget _buildOrderDetailsSection() {
    final fd = _ctrl.formData.value!;
    return Column(
      children: [
        // Customer searchable dropdown
        _fieldLabel('Customer *'),
        getVerticalSpace(6),
        Obx(() => _SearchableDropdown<CustomerOption>(
              hint: 'Search by phone or name…',
              options: fd.customers,
              selected: _ctrl.selectedCustomer.value,
              labelBuilder: (c) => c.displayLabel,
              onSelected: _ctrl.onCustomerChanged,
              searchFilter: (c, q) =>
                  c.name.toLowerCase().contains(q.toLowerCase()) ||
                  c.phone.contains(q),
            )),
        getVerticalSpace(14),
        _fieldLabel('Notes'),
        getVerticalSpace(6),
        _textArea(_ctrl.notesCtrl, 'Any order notes…', rows: 3),
      ],
    );
  }

  // ─── Section 2: Addresses ─────────────────────────────────────────────────

  Widget _buildAddressSection() {
    return Obx(() {
      final loading = _ctrl.isLoadingAddresses.value;
      if (loading) {
        return const Center(
            child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: Color(0xFF185FA5)),
        ));
      }
      return Column(
        children: [
          _buildAddressBlock(
            label: 'Billing Address *',
            options: _ctrl.billingOptions,
            ctrl: _ctrl.billingCtrl,
          ),
          const Divider(height: 24, color: Color(0xFFF2F2F7)),
          _buildAddressBlock(
            label: 'Shipping Address *',
            options: _ctrl.shippingOptions,
            ctrl: _ctrl.shippingCtrl,
          ),
          const Divider(height: 24, color: Color(0xFFF2F2F7)),
          _buildAddressBlock(
            label: 'Installation Address *',
            options: _ctrl.installationOptions,
            ctrl: _ctrl.installationCtrl,
          ),
        ],
      );
    });
  }

  Widget _buildAddressBlock({
    required String label,
    required RxList<AddressOption> options,
    required TextEditingController ctrl,
  }) {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fieldLabel(label),
            getVerticalSpace(6),
            if (options.isNotEmpty) ...[
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final opt = options[i];
                    return GestureDetector(
                      onTap: () => ctrl.text = opt.fullAddress,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1FB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: const Color(0xFFB3D1F0), width: 0.5),
                        ),
                        child: Text(
                          opt.fullAddress.length > 30
                              ? '${opt.fullAddress.substring(0, 30)}…'
                              : opt.fullAddress,
                          style: GoogleFonts.jost(
                              fontSize: 11,
                              color: const Color(0xFF185FA5),
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    );
                  },
                ),
              ),
              getVerticalSpace(8),
            ],
            _textArea(ctrl, 'Enter address…', rows: 3),
          ],
        ));
  }

  // ─── Section 3: Delivery Schedule ────────────────────────────────────────

  Widget _buildDeliveryScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Delivery Date *'),
        getVerticalSpace(6),
        Obx(() => GestureDetector(
              onTap: _pickDeliveryDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD0D0D8)),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 16, color: Color(0xFF185FA5)),
                    const SizedBox(width: 8),
                    Text(
                      _ctrl.selectedDeliveryDate.value == null
                          ? 'Select delivery date'
                          : _fmtDate(_ctrl.selectedDeliveryDate.value!),
                      style: GoogleFonts.jost(
                          fontSize: 14,
                          color:
                              _ctrl.selectedDeliveryDate.value == null
                                  ? kLightText
                                  : kDark),
                    ),
                  ],
                ),
              ),
            )),
        getVerticalSpace(14),
        _fieldLabel('Time Slots'),
        getVerticalSpace(6),
        Obx(() {
          // 1. Loading — always check first
          if (_ctrl.isLoadingSlots.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: Color(0xFF185FA5)),
              ),
            );
          }

          // 2. No date picked yet
          if (_ctrl.selectedDeliveryDate.value == null) {
            return Text(
              'Select a date to see available slots.',
              style: GoogleFonts.jost(fontSize: 13, color: kLightText),
            );
          }

          // 3. Date picked, API returned empty
          if (_ctrl.availableSlots.isEmpty) {
            return Text(
              'No slots available for this date.',
              style: GoogleFonts.jost(fontSize: 13, color: kLightText),
            );
          }

          // 4. Show slots
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _ctrl.availableSlots.map((slot) {
              final selected = _ctrl.selectedSlotIds.contains(slot.id);
              return GestureDetector(
                onTap: () => _ctrl.toggleSlot(slot.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF185FA5) : const Color(0xFFF0F0F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slot.label,
                        style: GoogleFonts.jost(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : kDark,
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => _ctrl.toggleSlot(slot.id),
                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Future<void> _pickDeliveryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _ctrl.selectedDeliveryDate.value ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: Color(0xFF185FA5)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      await _ctrl.onDeliveryDateChanged(picked);
    }
  }

  // ─── Section 4: Products ──────────────────────────────────────────────────

  Widget _buildProductsCard() {
    final fd = _ctrl.formData.value!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 16, color: kDark),
                const SizedBox(width: 6),
                Text('Product Items',
                    style: GoogleFonts.jost(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kDark)),
                const Spacer(),
                GestureDetector(
                  onTap: _ctrl.addProductLine,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF185FA5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text('Add Product',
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
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Obx(() => Column(
                  children: [
                    ...List.generate(_ctrl.productLines.length, (i) {
                      return _ProductLineRow(
                        key: ValueKey(_ctrl.productLines[i].id), // ← was ValueKey('prod_$i')
                        index: i,
                        entry: _ctrl.productLines[i],
                        inventory: fd.inventory,
                        canRemove: _ctrl.productLines.length > 1,
                        onProductChanged: (p) =>
                            _ctrl.setProductLineProduct(i, p),
                        onPriceChanged: (v) =>
                            _ctrl.setProductLinePrice(i, v),
                        onRemove: () => _ctrl.removeProductLine(i),
                      );
                    }),
                    // Sub total footer
                    const Divider(height: 20, color: Color(0xFFF2F2F7)),
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sub Total (Items)',
                            style: GoogleFonts.jost(
                                fontSize: 13,
                                color: kLightText,
                                fontWeight: FontWeight.w600)),
                        Obx(() => Text(
                              '₹${_ctrl.subTotal.value.toStringAsFixed(0)}',
                              style: GoogleFonts.jost(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: kDark),
                            )),
                      ],
                    ),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  // ─── Section 5: Exchange Products ────────────────────────────────────────

  Widget _buildExchangeCard() {
    final fd = _ctrl.formData.value!;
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
                const Icon(Icons.swap_horiz_rounded,
                    size: 16, color: Color(0xFF534AB7)),
                const SizedBox(width: 6),
                Text('Exchange Products',
                    style: GoogleFonts.jost(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF534AB7))),
                const Spacer(),
                GestureDetector(
                  onTap: _ctrl.addExchangeLine,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDFE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add,
                            size: 14, color: Color(0xFF534AB7)),
                        const SizedBox(width: 4),
                        Text('Add Exchange',
                            style: GoogleFonts.jost(
                                fontSize: 12,
                                color: const Color(0xFF534AB7),
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Obx(() {
              if (_ctrl.exchangeLines.isEmpty) {
                return Text('No exchange items. Tap "Add Exchange" to add.',
                    style: GoogleFonts.jost(
                        fontSize: 13, color: kLightText));
              }
              return Column(
                children: [
                  ...List.generate(_ctrl.exchangeLines.length, (i) {
                    return _ExchangeLineRow(
                      key: ValueKey('ex_$i'),
                      index: i,
                      entry: _ctrl.exchangeLines[i],
                      exchangeProducts: fd.exchangeProducts,
                      onProductChanged: (p) =>
                          _ctrl.setExchangeProduct(i, p),
                      onQtyChanged: (q) => _ctrl.setExchangeQty(i, q),
                      onPriceChanged: (v) =>
                          _ctrl.setExchangePrice(i, v),
                      onRemove: () => _ctrl.removeExchangeLine(i),
                    );
                  }),
                  const Divider(height: 20, color: Color(0xFFF2F2F7)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Exchange Sub Total',
                          style: GoogleFonts.jost(
                              fontSize: 13,
                              color: kLightText,
                              fontWeight: FontWeight.w600)),
                      Obx(() => Text(
                            '₹${_ctrl.exchangeSubTotal.value.toStringAsFixed(0)}',
                            style: GoogleFonts.jost(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF534AB7)),
                          )),
                    ],
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─── Section 6: Totals ────────────────────────────────────────────────────

  Widget _buildTotalsCard() {
    return _sectionCard(
      title: 'Order Total',
      icon: Icons.calculate_outlined,
      child: Obx(() => Column(
            children: [
              _totalRow('Sub Total (Items)',
                  '₹${_ctrl.subTotal.value.toStringAsFixed(0)}'),
              if (_ctrl.exchangeSubTotal.value > 0) ...[
                getVerticalSpace(8),
                _totalRow('(−) Exchange Sub Total',
                    '₹${_ctrl.exchangeSubTotal.value.toStringAsFixed(0)}',
                    valueColor: const Color(0xFF534AB7)),
                getVerticalSpace(8),
                _totalRow(
                    'Sub Total after Exchange',
                    '₹${_ctrl.subTotalAfterExchange.value.toStringAsFixed(0)}'),
              ],
              getVerticalSpace(10),
              // Discount input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Discount (if any)',
                      style: GoogleFonts.jost(
                          fontSize: 13, color: kLightText)),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'))
                      ],
                      style: GoogleFonts.jost(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF854F0B)),
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: GoogleFonts.jost(color: kLightText),
                        prefixText: '₹ ',
                        prefixStyle: GoogleFonts.jost(
                            color: kLightText, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                                color: Color(0xFFD0D0D8))),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                                color: Color(0xFFD0D0D8))),
                      ),
                      onChanged: (v) =>
                          _ctrl.setDiscount(double.tryParse(v) ?? 0),
                    ),
                  ),
                ],
              ),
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
                  Text(
                      '₹${_ctrl.grandTotal.value.toStringAsFixed(0)}',
                      style: GoogleFonts.jost(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF185FA5))),
                ],
              ),
            ],
          )),
    );
  }

  // ─── Section 7: Payments ──────────────────────────────────────────────────

  Widget _buildPaymentsCard() {
    final fd = _ctrl.formData.value!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    size: 16, color: Color(0xFF3B6D11)),
                const SizedBox(width: 6),
                Text('Payment Details',
                    style: GoogleFonts.jost(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3B6D11))),
                const Spacer(),
                GestureDetector(
                  onTap: _ctrl.addPaymentLine,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3DE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add,
                            size: 14, color: Color(0xFF3B6D11)),
                        const SizedBox(width: 4),
                        Text('Add Mode',
                            style: GoogleFonts.jost(
                                fontSize: 12,
                                color: const Color(0xFF3B6D11),
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Obx(() => Column(
                  children: [
                    ...List.generate(_ctrl.paymentLines.length, (i) {
                      return _PaymentLineRow(
                        key: ValueKey(_ctrl.paymentLines[i].id),
                        index: i,
                        entry: _ctrl.paymentLines[i],
                        modes: fd.paymentModes,
                        canRemove: _ctrl.paymentLines.length > 1,
                        onModeChanged: (m) =>
                            _ctrl.setPaymentMode(i, m),
                        onAmountChanged: (a) =>
                            _ctrl.setPaymentAmount(i, a),
                        onDetailsChanged: (d) =>
                            _ctrl.setPaymentDetails(i, d),
                        onRemove: () => _ctrl.removePaymentLine(i),
                      );
                    }),
                    const Divider(height: 20, color: Color(0xFFF2F2F7)),
                    // Totals row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('Total Payment',
                                  style: GoogleFonts.jost(
                                      fontSize: 11,
                                      color: kLightText)),
                              Obx(() => Text(
                                    '₹${_ctrl.totalPayment.value.toStringAsFixed(0)}',
                                    style: GoogleFonts.jost(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF3B6D11)),
                                  )),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: [
                              Text('Grand Total',
                                  style: GoogleFonts.jost(
                                      fontSize: 11,
                                      color: kLightText)),
                              Obx(() => Text(
                                    '₹${_ctrl.grandTotal.value.toStringAsFixed(0)}',
                                    style: GoogleFonts.jost(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF185FA5)),
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    getVerticalSpace(10),
                    // Balance alert
                    Obx(() {
                      final status = _ctrl.paymentStatus;
                      final diff = _ctrl.paymentDifference;
                      if (_ctrl.totalPayment.value == 0) {
                        return const SizedBox.shrink();
                      }
                      Color bg, textColor;
                      String msg;
                      if (status == 0) {
                        bg = const Color(0xFFEAF3DE);
                        textColor = const Color(0xFF3B6D11);
                        msg = '✓ Payment Matched!';
                      } else if (status == -1) {
                        bg = const Color(0xFFFAEEDA);
                        textColor = const Color(0xFF854F0B);
                        msg =
                            'Remaining: ₹${diff.toStringAsFixed(0)}';
                      } else {
                        bg = const Color(0xFFFCEBEB);
                        textColor = const Color(0xFFA32D2D);
                        msg =
                            'Excess: ₹${diff.toStringAsFixed(0)}';
                      }
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(msg,
                            style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: textColor)),
                      );
                    }),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  // ─── Section 8: Other Details (Staff + Delivery Inst) ────────────────────

  Widget _buildOtherDetailsSection() {
    final fd = _ctrl.formData.value!;
    return Column(
      children: [
        _fieldLabel('Order Finalizing Staff *'),
        getVerticalSpace(6),
        Obx(() => _SearchableDropdown<StaffOption>(
              hint: 'Search staff…',
              options: fd.staff,
              selected: _ctrl.selectedStaff.value,
              labelBuilder: (s) => s.displayLabel,
              onSelected: (s) => _ctrl.selectedStaff.value = s,
              searchFilter: (s, q) =>
                  s.name.toLowerCase().contains(q.toLowerCase()),
            )),
        getVerticalSpace(14),
        _fieldLabel('Delivery Instructions'),
        getVerticalSpace(6),
        _textArea(_ctrl.deliveryInstCtrl, 'Enter delivery instructions…',
            rows: 4),
      ],
    );
  }

  // ─── Submit row ───────────────────────────────────────────────────────────

  Widget _buildSubmitRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Get.back(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD0D0D8)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: Text('Cancel',
                style: GoogleFonts.jost(
                    fontWeight: FontWeight.w600, color: kDark)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Obx(() => ElevatedButton(
                onPressed: _ctrl.isSubmitting.value
                    ? null
                    : () async {
                        final ok = await _ctrl.submitOrder();
                        if (ok) {
                          Get.back(result: true);
                          Get.snackbar(
                            'Order Created',
                            'Order has been placed successfully.',
                            backgroundColor:
                                const Color(0xFFEAF3DE),
                            colorText: const Color(0xFF3B6D11),
                            duration: const Duration(seconds: 3),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185FA5),
                  disabledBackgroundColor:
                      const Color(0xFF185FA5).withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _ctrl.isSubmitting.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Text('Submit Order',
                        style: GoogleFonts.jost(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
              )),
        ),
      ],
    );
  }

  // ─── Error state ──────────────────────────────────────────────────────────

  Widget _buildLoadError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 48, color: Colors.grey.shade300),
          getVerticalSpace(12),
          Obx(() => Text(_ctrl.formError.value,
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.jost(fontSize: 14, color: kLightText))),
          getVerticalSpace(16),
          ElevatedButton(
            onPressed: () => _ctrl.onInit(),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF185FA5)),
            child: Text('Retry',
                style: GoogleFonts.jost(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── Shared helpers ───────────────────────────────────────────────────────

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Color? accentColor,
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
                Text(title,
                    style: GoogleFonts.jost(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: child),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(label,
        style: GoogleFonts.jost(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: kLightText));
  }

  Widget _textArea(TextEditingController ctrl, String hint,
      {int rows = 3}) {
    return TextField(
      controller: ctrl,
      maxLines: rows,
      style: GoogleFonts.jost(fontSize: 13, color: kDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.jost(color: kLightText, fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
    );
  }

  Widget _totalRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.jost(fontSize: 13, color: kLightText)),
        Text(value,
            style: GoogleFonts.jost(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? kDark)),
      ],
    );
  }

  String _todayLabel() {
    final d = DateTime.now();
    const m = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${m[d.month]} ${d.year}';
  }

  String _fmtDate(DateTime d) {
    const m = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${m[d.month]} ${d.year}';
  }
}

// ─── Product line row widget ──────────────────────────────────────────────────

class _ProductLineRow extends StatefulWidget {
  final int index;
  final OrderItemEntry entry;
  final List<ProductInvOption> inventory;
  final bool canRemove;
  final ValueChanged<ProductInvOption?> onProductChanged;
  final ValueChanged<double> onPriceChanged;
  final VoidCallback onRemove;

  const _ProductLineRow({
    Key? key,
    required this.index,
    required this.entry,
    required this.inventory,
    required this.canRemove,
    required this.onProductChanged,
    required this.onPriceChanged,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<_ProductLineRow> createState() => _ProductLineRowState();
}

class _ProductLineRowState extends State<_ProductLineRow> {
  final TextEditingController _priceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.entry.price > 0) {
      _priceCtrl.text = widget.entry.price.toStringAsFixed(0);
    }
  }
  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Product ${widget.index + 1}',
                  style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: kLightText)),
              const Spacer(),
              if (widget.canRemove)
                GestureDetector(
                  onTap: widget.onRemove,
                  child: const Icon(Icons.remove_circle_outline,
                      size: 18, color: Color(0xFFA32D2D)),
                ),
            ],
          ),
          getVerticalSpace(8),
          // Product searchable dropdown
          _SearchableDropdown<ProductInvOption>(
            hint: 'Search product…',
            options: widget.inventory,
            selected: widget.entry.product,
            labelBuilder: (p) => p.displayLabel,
            onSelected: widget.onProductChanged,
            searchFilter: (p, q) =>
                p.productName.toLowerCase().contains(q.toLowerCase()) ||
                (p.productCode
                        ?.toLowerCase()
                        .contains(q.toLowerCase()) ??
                    false) ||
                (p.slNo?.toLowerCase().contains(q.toLowerCase()) ??
                    false),
          ),
          getVerticalSpace(8),
          // Price input
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(r'^\d+\.?\d{0,2}'))
            ],
            style: GoogleFonts.jost(fontSize: 14, color: kDark),
            decoration: InputDecoration(
              hintText: 'Enter Price',
              hintStyle:
                  GoogleFonts.jost(color: kLightText, fontSize: 13),
              prefixText: '₹ ',
              prefixStyle:
                  GoogleFonts.jost(color: kLightText, fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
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
            onChanged: (v) =>
                widget.onPriceChanged(double.tryParse(v) ?? 0),
          ),
        ],
      ),
    );
  }
}

// ─── Exchange line row widget ─────────────────────────────────────────────────

class _ExchangeLineRow extends StatefulWidget {
  final int index;
  final ExchangeItemEntry entry;
  final List<ExchangeProductOption> exchangeProducts;
  final ValueChanged<ExchangeProductOption?> onProductChanged;
  final ValueChanged<int> onQtyChanged;
  final ValueChanged<double> onPriceChanged;
  final VoidCallback onRemove;

  const _ExchangeLineRow({
    Key? key,
    required this.index,
    required this.entry,
    required this.exchangeProducts,
    required this.onProductChanged,
    required this.onQtyChanged,
    required this.onPriceChanged,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<_ExchangeLineRow> createState() => _ExchangeLineRowState();
}

class _ExchangeLineRowState extends State<_ExchangeLineRow> {
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _qtyCtrl =
      TextEditingController(text: '1');

  @override
  void dispose() {
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD8D5F5), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Exchange ${widget.index + 1}',
                  style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF534AB7))),
              const Spacer(),
              GestureDetector(
                onTap: widget.onRemove,
                child: const Icon(Icons.remove_circle_outline,
                    size: 18, color: Color(0xFFA32D2D)),
              ),
            ],
          ),
          getVerticalSpace(8),
          _SearchableDropdown<ExchangeProductOption>(
            hint: 'Search exchange product…',
            options: widget.exchangeProducts,
            selected: widget.entry.product,
            labelBuilder: (p) => p.name,
            onSelected: widget.onProductChanged,
            searchFilter: (p, q) =>
                p.name.toLowerCase().contains(q.toLowerCase()),
          ),
          getVerticalSpace(8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  style: GoogleFonts.jost(fontSize: 14, color: kDark),
                  decoration: _inputDecor('Qty'),
                  onChanged: (v) =>
                      widget.onQtyChanged(int.tryParse(v) ?? 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'))
                  ],
                  style: GoogleFonts.jost(fontSize: 14, color: kDark),
                  decoration: _inputDecor('Price').copyWith(
                      prefixText: '₹ ',
                      prefixStyle: GoogleFonts.jost(
                          color: kLightText, fontSize: 13)),
                  onChanged: (v) =>
                      widget.onPriceChanged(double.tryParse(v) ?? 0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecor(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.jost(color: kLightText, fontSize: 13),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
      );
}

// ─── Payment line row widget ──────────────────────────────────────────────────

class _PaymentLineRow extends StatefulWidget {
  final int index;
  final PaymentEntry entry;
  final List<PaymentModeOption> modes;
  final bool canRemove;
  final ValueChanged<PaymentModeOption?> onModeChanged;
  final ValueChanged<double> onAmountChanged;
  final ValueChanged<String> onDetailsChanged;
  final VoidCallback onRemove;

  const _PaymentLineRow({
    Key? key,
    required this.index,
    required this.entry,
    required this.modes,
    required this.canRemove,
    required this.onModeChanged,
    required this.onAmountChanged,
    required this.onDetailsChanged,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<_PaymentLineRow> createState() => _PaymentLineRowState();
}

class _PaymentLineRowState extends State<_PaymentLineRow> {
  final TextEditingController _amtCtrl = TextEditingController();
  final TextEditingController _detCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill from existing data so re-mounted widgets don't show empty
    if (widget.entry.amount > 0) {
      _amtCtrl.text = widget.entry.amount.toStringAsFixed(0);
    }
    _detCtrl.text = widget.entry.details;
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _detCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3FAF0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCDE8C4), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Payment ${widget.index + 1}',
                  style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3B6D11))),
              const Spacer(),
              if (widget.canRemove)
                GestureDetector(
                  onTap: widget.onRemove,
                  child: const Icon(Icons.remove_circle_outline,
                      size: 18, color: Color(0xFFA32D2D)),
                ),
            ],
          ),
          getVerticalSpace(8),
          // Mode dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD0D0D8)),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PaymentModeOption>(
                isExpanded: true,
                hint: Text('Select Payment Mode',
                    style: GoogleFonts.jost(
                        fontSize: 13, color: kLightText)),
                value: widget.entry.mode,
                items: widget.modes
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.name,
                              style: GoogleFonts.jost(
                                  fontSize: 13, color: kDark)),
                        ))
                    .toList(),
                onChanged: widget.onModeChanged,
              ),
            ),
          ),
          getVerticalSpace(8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amtCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'))
                  ],
                  style: GoogleFonts.jost(fontSize: 14, color: kDark),
                  decoration: _inputDecor('Amount').copyWith(
                      prefixText: '₹ ',
                      prefixStyle: GoogleFonts.jost(
                          color: kLightText, fontSize: 13)),
                  onChanged: (v) =>
                      widget.onAmountChanged(double.tryParse(v) ?? 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _detCtrl,
                  style: GoogleFonts.jost(fontSize: 13, color: kDark),
                  decoration:
                      _inputDecor('Transaction ID / Cheque No.'),
                  onChanged: widget.onDetailsChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecor(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.jost(color: kLightText, fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
      );
}

// ─── Reusable searchable dropdown ────────────────────────────────────────────

class _SearchableDropdown<T> extends StatefulWidget {
  final String hint;
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final void Function(T?) onSelected;
  final bool Function(T, String) searchFilter;

  const _SearchableDropdown({
    Key? key,
    required this.hint,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
    required this.searchFilter,
  }) : super(key: key);

  @override
  State<_SearchableDropdown<T>> createState() =>
      _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T>
    extends State<_SearchableDropdown<T>> {
  void _openSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _SearchSheet<T>(
        hint: widget.hint,
        options: widget.options,
        labelBuilder: widget.labelBuilder,
        searchFilter: widget.searchFilter,
        onSelected: (item) {
          widget.onSelected(item);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.selected != null;
    return GestureDetector(
      onTap: _openSheet,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: Border.all(
              color: hasValue
                  ? const Color(0xFF185FA5)
                  : const Color(0xFFD0D0D8)),
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hasValue
                    ? widget.labelBuilder(widget.selected as T)
                    : widget.hint,
                style: GoogleFonts.jost(
                    fontSize: 13,
                    color: hasValue ? kDark : kLightText),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded,
                color: hasValue
                    ? const Color(0xFF185FA5)
                    : kLightText,
                size: 20),
          ],
        ),
      ),
    );
  }
}

class _SearchSheet<T> extends StatefulWidget {
  final String hint;
  final List<T> options;
  final String Function(T) labelBuilder;
  final bool Function(T, String) searchFilter;
  final void Function(T) onSelected;

  const _SearchSheet({
    required this.hint,
    required this.options,
    required this.labelBuilder,
    required this.searchFilter,
    required this.onSelected,
  });

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  String _query = '';
  late List<T> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.options;
  }

  void _onSearch(String q) {
    setState(() {
      _query = q;
      _filtered = q.isEmpty
          ? widget.options
          : widget.options
              .where((o) => widget.searchFilter(o, q))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40,
            height: 4,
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
                hintText: widget.hint,
                hintStyle:
                    GoogleFonts.jost(color: kLightText, fontSize: 13),
                prefixIcon: const Icon(Icons.search,
                    color: Color(0xFF185FA5), size: 20),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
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
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Text('No results for "$_query"',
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
                      final item = _filtered[i];
                      return ListTile(
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                        title: Text(
                          widget.labelBuilder(item),
                          style: GoogleFonts.jost(
                              fontSize: 13, color: kDark),
                        ),
                        onTap: () => widget.onSelected(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
