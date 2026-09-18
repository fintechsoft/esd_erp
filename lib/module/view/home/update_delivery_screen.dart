import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controller/order_list_controller.dart';


class UpdateDeliveryScreen extends StatefulWidget {
  final int orderId;
  final String orderNo;
  final String customerName;
  final String? existingDeliveryDate;

  const UpdateDeliveryScreen({
    super.key,
    required this.orderId,
    required this.orderNo,
    required this.customerName,
    this.existingDeliveryDate,
  });

  @override
  State<UpdateDeliveryScreen> createState() =>
      _UpdateDeliveryScreenState();
}

class _UpdateDeliveryScreenState
    extends State<UpdateDeliveryScreen> {

  final OrderController controller =
  Get.find<OrderController>();

  final ImagePicker _picker =
  ImagePicker();

  File? _deliveryPhoto;

  DateTime? _deliveryDate;

  @override
  void initState() {
    super.initState();

    // If delivery date already exists,
    // show it when screen opens.
    if (widget.existingDeliveryDate != null &&
        widget.existingDeliveryDate!.isNotEmpty) {
      try {
        _deliveryDate =
            DateTime.parse(
              widget.existingDeliveryDate!,
            );
      } catch (_) {}
    }
  }

  // ============================================================
  // IMAGE PICKER
  // ============================================================

  Future<void> _pickImage(
      ImageSource source,
      ) async {
    try {
      final XFile? picked =
      await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (picked == null) {
        return;
      }

      setState(() {
        _deliveryPhoto =
            File(picked.path);
      });
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to select image.',
        snackPosition:
        SnackPosition.BOTTOM,
      );
    }
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final DateTime? picked =
    await showDatePicker(
      context: context,

      initialDate:
      _deliveryDate ?? now,

      firstDate:
      DateTime(2020),

      lastDate:
      DateTime(now.year + 2),
    );

    if (picked != null) {
      setState(() {
        _deliveryDate = picked;
      });
    }
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _displayDate() {
    if (_deliveryDate == null) {
      return 'Select delivery date';
    }

    return '${_deliveryDate!.day.toString().padLeft(2, '0')}-'
        '${_deliveryDate!.month.toString().padLeft(2, '0')}-'
        '${_deliveryDate!.year}';
  }

  String _apiDate() {
    return '${_deliveryDate!.year}-'
        '${_deliveryDate!.month.toString().padLeft(2, '0')}-'
        '${_deliveryDate!.day.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // SAVE DELIVERY
  // ============================================================

  Future<void> _saveDelivery() async {

    // ----------------------------------------------------------
    // Date validation
    // ----------------------------------------------------------

    if (_deliveryDate == null) {
      Get.snackbar(
        'Required',
        'Please select delivery date.',
        snackPosition:
        SnackPosition.BOTTOM,
      );

      return;
    }

    // ----------------------------------------------------------
    // Image validation
    // ----------------------------------------------------------

    if (_deliveryPhoto == null) {
      Get.snackbar(
        'Required',
        'Please upload delivery photo.',
        snackPosition:
        SnackPosition.BOTTOM,
      );

      return;
    }

    // ----------------------------------------------------------
    // Submit
    // ----------------------------------------------------------

    final bool success =
    await controller.updateDelivery(
      orderId: widget.orderId,
      deliveryDate: _apiDate(),
      deliveryPhoto:
      _deliveryPhoto!,
    );

    // ----------------------------------------------------------
    // Success
    // ----------------------------------------------------------

    if (success) {

      Get.back(
        result: true,
      );

      Get.snackbar(
        'Success',
        'Delivery updated successfully.',
        snackPosition:
        SnackPosition.BOTTOM,
      );

      return;
    }

    // ----------------------------------------------------------
    // Error
    // ----------------------------------------------------------

    Get.snackbar(
      'Error',
      controller.deliveryErrorMsg.value.isNotEmpty
          ? controller.deliveryErrorMsg.value
          : 'Failed to update delivery.',
      snackPosition:
      SnackPosition.BOTTOM,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text('Update Delivery'),
      ),

      body: Obx(
            () => SingleChildScrollView(
          padding:
          const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // ==================================================
              // ORDER INFORMATION
              // ==================================================

              Text(
                'Order #${widget.orderNo}',
                style:
                const TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                widget.customerName,
                style:
                TextStyle(
                  fontSize: 16,
                  color:
                  Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // DELIVERY DATE
              // ==================================================

              const Text(
                'Delivery Date',
                style:
                TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              InkWell(
                onTap:
                controller.isUpdatingDelivery.value
                    ? null
                    : _selectDate,

                borderRadius:
                BorderRadius.circular(14),

                child: Container(
                  width:
                  double.infinity,

                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),

                  decoration:
                  BoxDecoration(
                    border: Border.all(
                      color:
                      Colors.grey.shade300,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      14,
                    ),
                  ),

                  child: Row(
                    children: [

                      Icon(
                        Icons
                            .calendar_month_outlined,
                        color:
                        Colors.grey.shade700,
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Text(
                        _displayDate(),
                        style:
                        const TextStyle(
                          fontSize: 16,
                        ),
                      ),

                      const Spacer(),

                      const Icon(
                        Icons
                            .keyboard_arrow_down,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // DELIVERY PHOTO
              // ==================================================

              const Text(
                'Delivery Photo',
                style:
                TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              if (_deliveryPhoto != null)

                ClipRRect(
                  borderRadius:
                  BorderRadius.circular(
                    16,
                  ),

                  child: Image.file(
                    _deliveryPhoto!,
                    width:
                    double.infinity,
                    height: 280,
                    fit:
                    BoxFit.cover,
                  ),
                )

              else

                Container(
                  width:
                  double.infinity,
                  height: 250,

                  decoration:
                  BoxDecoration(
                    color:
                    Colors.grey.shade100,

                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),

                    border: Border.all(
                      color:
                      Colors.grey.shade300,
                    ),
                  ),

                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      Icon(
                        Icons
                            .camera_alt_outlined,
                        size: 58,
                        color:
                        Colors.grey.shade500,
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Text(
                        'No delivery photo selected',
                        style:
                        TextStyle(
                          fontSize: 15,
                          color:
                          Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // ==================================================
              // CAMERA / GALLERY
              // ==================================================

              Row(
                children: [

                  Expanded(
                    child:
                    OutlinedButton.icon(
                      onPressed:
                      controller
                          .isUpdatingDelivery
                          .value
                          ? null
                          : () {
                        _pickImage(
                          ImageSource
                              .camera,
                        );
                      },

                      icon: const Icon(
                        Icons.camera_alt,
                      ),

                      label:
                      const Text(
                        'Camera',
                      ),

                      style:
                      OutlinedButton.styleFrom(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child:
                    OutlinedButton.icon(
                      onPressed:
                      controller
                          .isUpdatingDelivery
                          .value
                          ? null
                          : () {
                        _pickImage(
                          ImageSource
                              .gallery,
                        );
                      },

                      icon: const Icon(
                        Icons
                            .photo_library_outlined,
                      ),

                      label:
                      const Text(
                        'Gallery',
                      ),

                      style:
                      OutlinedButton.styleFrom(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),

              // ==================================================
              // SAVE BUTTON
              // ==================================================

              SizedBox(
                width:
                double.infinity,
                height: 54,

                child:
                ElevatedButton.icon(

                  onPressed:
                  controller
                      .isUpdatingDelivery
                      .value
                      ? null
                      : _saveDelivery,

                  icon:

                  controller
                      .isUpdatingDelivery
                      .value

                      ? const SizedBox(
                    width: 21,
                    height: 21,

                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color:
                      Colors.white,
                    ),
                  )

                      : const Icon(
                    Icons
                        .check_circle_outline,
                  ),

                  label:

                  Text(
                    controller
                        .isUpdatingDelivery
                        .value
                        ? 'Saving...'
                        : 'Save Delivery',
                  ),

                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    const Color(
                      0xFF2167A8,
                    ),

                    foregroundColor:
                    Colors.white,

                    disabledBackgroundColor:
                    Colors.grey,

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}