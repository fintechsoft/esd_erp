class DeliveryDispatch {
  final int id;
  final int orderId;
  final int productId;
  final int qty;
  final String dispatchStatus; // pending | dispatched | ...
  final String deliveryStatus; // pending | delivered | ...
  final String? deliveryPhoto;
  final String? dispatchPhoto;

  DeliveryDispatch({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.qty,
    this.dispatchStatus = 'pending',
    this.deliveryStatus = 'pending',
    this.deliveryPhoto,
    this.dispatchPhoto,
  });

  factory DeliveryDispatch.fromJson(Map j) {
    return DeliveryDispatch(
      id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
      orderId: int.tryParse(j['order_id']?.toString() ?? '') ?? 0,
      productId: int.tryParse(j['product_id']?.toString() ?? '') ?? 0,
      qty: int.tryParse(j['qty']?.toString() ?? '') ?? 0,
      dispatchStatus: j['dispatch_status']?.toString() ?? 'pending',
      deliveryStatus: j['delivery_status']?.toString() ?? 'pending',
      deliveryPhoto: j['delivery_photo']?.toString(),
      dispatchPhoto: j['dispatch_photo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_id': orderId,
    'product_id': productId,
    'qty': qty,
    'dispatch_status': dispatchStatus,
    'delivery_status': deliveryStatus,
    'delivery_photo': deliveryPhoto,
    'dispatch_photo': dispatchPhoto,
  };

  bool get isDispatched => dispatchStatus.toLowerCase() != 'pending';
  bool get isDelivered => deliveryStatus.toLowerCase() != 'pending';

  DeliveryDispatch copyWith({
    String? deliveryPersonDetails,
    String? dispatchPersonDetails,
    String? dispatchStatus,
    String? deliveryStatus,
    String? deliveryPhoto,
    String? dispatchPhoto,
  }) {
    return DeliveryDispatch(
      id: id,
      orderId: orderId,
      productId: productId,
      qty: qty,
      dispatchStatus: dispatchStatus ?? this.dispatchStatus,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      deliveryPhoto: deliveryPhoto ?? this.deliveryPhoto,
      dispatchPhoto: dispatchPhoto ?? this.dispatchPhoto,
    );
  }
}