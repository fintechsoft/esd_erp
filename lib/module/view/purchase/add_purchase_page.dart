import 'package:esderp/module/controller/purchase_controller.dart';
import 'package:esderp/module/model/Vendor.dart';
import 'package:esderp/module/model/warehouse.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/view/purchase/barcode_scanner_page.dart';

class ProductOption {
  final int id;
  final String name;
  final String code;
  ProductOption({required this.id, required this.name, required this.code});
  factory ProductOption.fromJson(Map j) => ProductOption(
    id: int.tryParse(j['id'].toString()) ?? 0,
    name: j['name'] ?? '',
    code: j['code'] ?? '',
  );
  String get label => '$code → $name';
}

class PurchaseLine {
  ProductOption? product;
  final priceCtrl = TextEditingController(text: '0');
  final qtyCtrl   = TextEditingController();
  // serial controllers, one per qty
  List<TextEditingController> serialCtrls = [];
  // serial validation state: null=unchecked, true=ok, false=error
  List<String?> serialErrors = [];

  void updateSerials() {
    final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
    while (serialCtrls.length < qty) {
      serialCtrls.add(TextEditingController());
      serialErrors.add(null);
    }
    while (serialCtrls.length > qty) {
      serialCtrls.removeLast().dispose();
      serialErrors.removeLast();
    }
  }

  void dispose() {
    priceCtrl.dispose();
    qtyCtrl.dispose();
    for (final c in serialCtrls) c.dispose();
  }
}

// ── Page ─────────────────────────────────────────────────────────────────────

class AddPurchasePage extends StatefulWidget {
  final int? purchaseId;
  const AddPurchasePage({Key? key, this.purchaseId}) : super(key: key);

  @override
  State<AddPurchasePage> createState() => AddPurchasePageState();
}

class AddPurchasePageState extends State<AddPurchasePage> {
  final PurchaseController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    if (widget.purchaseId != null) {
      // load dropdown data first, then prefill from the existing record
      _controller.loadFormData().then((_) {
        _controller.loadPurchaseForEdit(widget.purchaseId!);
      });
    } else {
      _controller.resetForm();
      _controller.loadFormData();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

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
        title: Obx(() => Text(
          _controller.isEditMode.value ? 'Edit Stock In' : 'New Stock In',
          style: GoogleFonts.jost(
            fontSize: getTextSize(17),
            fontWeight: FontWeight.w700,
            color: kDark,
          ),
        )),
        actions: [
          Obx(() => _controller.isSubmitting.value
              ? const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          )
              : TextButton(
            onPressed: _controller.isSubmitting.value
                ? null
                : () async  {
              final ok = await _controller.submit();
              debugPrint('AddPurchasePage: submit() returned $ok');
              if (ok && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
            child: Text(
              'Submit',
              style: GoogleFonts.jost(
                fontSize: getTextSize(15),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF185FA5),
              ),
            ),
          )),
        ],
      ),
      body:Obx(() {
        if (_controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
      return Form(
        key: _controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Vendor Details ──────────────────────────────────────
            _sectionCard(
              title: 'Vendor Details',
              children: [
                // VENDOR
                Obx(() => _SearchableDropdown<Vendor>(
                  hint: 'Search vendor…',
                  options: _controller.vendors,
                  selected: _controller.selectedVendor.value,
                  labelBuilder: (v) => v.name,
                  onSelected: (v) => _controller.selectedVendor.value = v,
                  searchFilter: (v, q) =>
                      v.name.toLowerCase().contains(q.toLowerCase()),
                )),
                getVerticalSpace(14),
// WAREHOUSE
                Obx(() => _SearchableDropdown<Warehouse>(
                  hint: 'Search warehouse…',
                  options: _controller.warehouses,
                  selected: _controller.selectedWarehouse.value,
                  labelBuilder: (w) => w.name,
                  onSelected: (w) => _controller.selectedWarehouse.value = w,
                  searchFilter: (w, q) =>
                      w.name.toLowerCase().contains(q.toLowerCase()),
                )),
              ],
            ),
            getVerticalSpace(14),

            // ── Other Details ───────────────────────────────────────
            _sectionCard(
              title: 'Other Details',
              children: [
                _inputField(
                  label: 'Date',
                  controller: _controller.dateCtrl,
                  readOnly: true,
                  suffixIcon: Icons.calendar_today_outlined,
                  onTap: () => _controller.pickDate(context),
                  validator: (v) => v == null || v.isEmpty ? 'Please select a date' : null,
                ),
                getVerticalSpace(14),
                _inputField(
                  label: 'Ref. No.',
                  controller: _controller.refCtrl,
                  hint: 'Enter Stock In Ref. No.',
                  validator: (v) => v == null || v.isEmpty ? 'Ref. No. is required' : null,
                ),
                getVerticalSpace(14),
                _inputField(
                  label: 'Notes',
                  controller: _controller.notesCtrl,
                  hint: 'Stock In notes (optional)',
                  maxLines: 3,
                ),
              ],
            ),
            getVerticalSpace(14),

            // ── Product Lines ───────────────────────────────────────
            _sectionCard(
              title: 'Products',
              trailing: GestureDetector(
                onTap: _controller.addProductLine,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF185FA5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Add Product',
                        style: GoogleFonts.jost(
                          fontSize: getTextSize(12),
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              children: [
                Obx(() => Column(
                  children: _controller.lines.asMap().entries.map((entry) {
                    final i    = entry.key;
                    final line = entry.value;
                    return Column(
                      children: [
                        if (i > 0) const Divider(height: 24, color: Color(0xFFF2F2F7)),
                        _buildProductLine(i, line),
                      ],
                    );
                  }).toList(),
                )),
              ],
            ),
            getVerticalSpace(24),

            // ── Submit button ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _controller.isSubmitting.value
                    ? null
                    : () async {
                  final ok = await _controller.submit();
                  if (ok && context.mounted) {
                    Navigator.of(context).pop(true);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185FA5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _controller.isSubmitting.value
                    ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                    : Text(
                  'Submit Purchase',
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(15),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            getVerticalSpace(32),
          ],
        ),
      );
  }),
    );
  }

  // ── Product line widget ───────────────────────────────────────────────────

  Widget _buildProductLine(int index, PurchaseLine line) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row: "Product #N" + remove button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Product #${index + 1}',
              style: GoogleFonts.jost(
                fontSize: getTextSize(13),
                fontWeight: FontWeight.w600,
                color: kLightText,
              ),
            ),
            if (index > 0)
              GestureDetector(
                onTap: () => _controller.removeProductLine(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.delete_outline,
                      color: Colors.red.shade700, size: 18),
                ),
              ),
          ],
        ),
        getVerticalSpace(10),
        _SearchableDropdown<ProductOption>(
          hint: 'Search by name or code…',
          options: _controller.products,
          selected: line.product,
          labelBuilder: (p) => p.label,
          onSelected: (p) {
            line.product = p;
            _controller.lines.refresh();
          },
          searchFilter: (p, q) =>
          p.name.toLowerCase().contains(q.toLowerCase()) ||
              p.code.toLowerCase().contains(q.toLowerCase()),
        ),
        getVerticalSpace(10),

        // Price + Qty row
        Row(
          children: [
            Expanded(
              child: _inputField(
                label: 'Price',
                controller: line.priceCtrl,
                keyboardType: TextInputType.number,
                hint: '0',
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _inputField(
                label: 'Quantity',
                controller: line.qtyCtrl,
                keyboardType: TextInputType.number,
                hint: '1',
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1) return 'Min 1';
                  return null;
                },
                onChanged: (_) {
                  line.updateSerials();
                  _controller.lines.refresh();
                },
              ),
            ),
          ],
        ),

        // Serial number inputs
        if (line.serialCtrls.isNotEmpty) ...[
          getVerticalSpace(10),
          Text(
            'Serial Numbers',
            style: GoogleFonts.jost(
              fontSize: getTextSize(12),
              fontWeight: FontWeight.w600,
              color: kLightText,
            ),
          ),
          getVerticalSpace(6),
          ...line.serialCtrls.asMap().entries.map((e) {
            final si  = e.key;
            final ctrl = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _serialField(
                index: si,
                ctrl: ctrl,
                error: line.serialErrors.length > si
                    ? line.serialErrors[si]
                    : null,
                productId: line.product?.id,
                allCtrls: line.serialCtrls,
                onValidated: (err) => setState(() {
                  if (line.serialErrors.length > si) {
                    line.serialErrors[si] = err;
                  }
                }),
              ),
            );
          }).toList(),
        ],
      ],
    );
  }

  // ── Serial field with DB check ────────────────────────────────────────────

  // Widget _serialField({
  //   required int index,
  //   required TextEditingController ctrl,
  //   required String? error,
  //   required int? productId,
  //   required List<TextEditingController> allCtrls,
  //   required ValueChanged<String?> onValidated,
  // }) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       TextFormField(
  //         controller: ctrl,
  //         style: GoogleFonts.jost(fontSize: getTextSize(13)),
  //         decoration: InputDecoration(
  //           hintText: 'Serial No. ${index + 1}',
  //           hintStyle: GoogleFonts.jost(
  //               fontSize: getTextSize(13), color: kLightText),
  //           filled: true,
  //           fillColor: Colors.white,
  //           contentPadding:
  //           const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  //           border: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(10),
  //             borderSide: BorderSide(
  //               color: error != null
  //                   ? Colors.red
  //                   : const Color(0xFFE5E5EA),
  //             ),
  //           ),
  //           enabledBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(10),
  //             borderSide: BorderSide(
  //               color: error != null
  //                   ? Colors.red
  //                   : const Color(0xFFE5E5EA),
  //             ),
  //           ),
  //           focusedBorder: OutlineInputBorder(
  //             borderRadius: BorderRadius.circular(10),
  //             borderSide: BorderSide(
  //               color: error != null
  //                   ? Colors.red
  //                   : const Color(0xFF185FA5),
  //             ),
  //           ),
  //         ),
  //         onChanged: (val) async {
  //           // Check for duplicates within the same product line first
  //           final trimmed = val.trim().toLowerCase();
  //           if (trimmed.isEmpty) {
  //             onValidated(null);
  //             return;
  //           }
  //
  //           // Duplicate check within current lines
  //           final duplicateInLine = allCtrls
  //               .where((c) => c != ctrl)
  //               .any((c) => c.text.trim().toLowerCase() == trimmed);
  //
  //           if (duplicateInLine) {
  //             onValidated('Duplicate serial in this entry');
  //             return;
  //           }
  //
  //           // DB check
  //           if (productId != null) {
  //             final available = await _controller.checkSerial(val.trim(), productId);
  //             onValidated(available ? null : 'Serial already exists in database');
  //           }
  //         },
  //       ),
  //       if (error != null)
  //         Padding(
  //           padding: const EdgeInsets.only(top: 4, left: 4),
  //           child: Text(
  //             error,
  //             style: GoogleFonts.jost(
  //               fontSize: getTextSize(11),
  //               color: Colors.red.shade700,
  //             ),
  //           ),
  //         ),
  //     ],
  //   );
  // }

// Replace the entire _serialField method with:

  Widget _serialField({
    required int index,
    required TextEditingController ctrl,
    required String? error,
    required int? productId,
    required List<TextEditingController> allCtrls,
    required ValueChanged<String?> onValidated,
  }) {
    // Shared by both manual typing (onChanged) and barcode scan, so there's
    // exactly one place that decides whether a serial is valid.
    Future<void> validate(String val) async {
      final trimmed = val.trim().toLowerCase();
      if (trimmed.isEmpty) {
        onValidated(null);
        return;
      }

      final duplicateInLine = allCtrls
          .where((c) => c != ctrl)
          .any((c) => c.text.trim().toLowerCase() == trimmed);

      if (duplicateInLine) {
        onValidated('Duplicate serial in this entry');
        return;
      }

      if (productId != null) {
        final available = await _controller.checkSerial(val.trim(), productId);
        onValidated(available ? null : 'Serial already exists in database');
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: ctrl,
          style: GoogleFonts.jost(fontSize: getTextSize(13)),
          decoration: InputDecoration(
            hintText: 'Serial No. ${index + 1}',
            hintStyle: GoogleFonts.jost(fontSize: getTextSize(13), color: kLightText),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            suffixIcon: IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20, color: Color(0xFF185FA5)),
              tooltip: 'Scan barcode',
              onPressed: () async {
                final scanned = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
                );
                if (scanned != null && scanned.isNotEmpty) {
                  ctrl.text = scanned;
                  await validate(scanned);
                }
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? Colors.red : const Color(0xFFE5E5EA)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? Colors.red : const Color(0xFFE5E5EA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? Colors.red : const Color(0xFF185FA5)),
            ),
          ),
          onChanged: validate,
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(error, style: GoogleFonts.jost(fontSize: getTextSize(11), color: Colors.red.shade700)),
          ),
      ],
    );
  }

  // ── Reusable widgets ──────────────────────────────────────────────────────

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
    Widget? trailing,
  }) {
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
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(14),
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          const Divider(height: 16, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool readOnly = false,
    IconData? suffixIcon,
    VoidCallback? onTap,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.jost(
            fontSize: getTextSize(12),
            fontWeight: FontWeight.w500,
            color: kLightText,
          ),
        ),
        getVerticalSpace(6),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          keyboardType: keyboardType,
          onChanged: onChanged,
          validator: validator,
          style: GoogleFonts.jost(fontSize: getTextSize(13), color: kDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
            GoogleFonts.jost(fontSize: getTextSize(13), color: kLightText),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, size: 18, color: kLightText)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF185FA5)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }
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

class _SearchableDropdownState<T> extends State<_SearchableDropdown<T>> {
  void _openSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
                color: hasValue ? const Color(0xFF185FA5) : kLightText,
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
          : widget.options.where((o) => widget.searchFilter(o, q)).toList();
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
                hintText: widget.hint,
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
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  title: Text(widget.labelBuilder(item),
                      style:
                      GoogleFonts.jost(fontSize: 13, color: kDark)),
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