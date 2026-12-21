
class OrderModel {
  final int orderId;
  final int? user;
  final String? orderNumber;
  final String? customerEmail;
  final String? customerName;

  final double totalAmount;
  final double appliedDiscount;
  final double taxAmount;
  final double shippingCharge;
  final double finalAmount;

  final int? coupon;
  final String? couponCode;

  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;

  final String orderStatus;
  final String? paymentProof;
  final String? orderNotes;
  final String paymentStatus;

  final String? shippingAddress;
  final String? billingAddress;

  final String? trackingNumber;
  final String? courierName;

  final bool isActive;
  final String? adminDescription;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final List<OrderItemModel> items;

  const OrderModel({
    required this.orderId,
    this.user,
    this.orderNumber,
    this.customerEmail,
    this.customerName,
    required this.totalAmount,
    required this.appliedDiscount,
    required this.taxAmount,
    required this.shippingCharge,
    required this.finalAmount,
    required this.paymentStatus,
    this.coupon,
    this.couponCode,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    required this.orderStatus,
    this.paymentProof,
    this.orderNotes,
    this.shippingAddress,
    this.billingAddress,
    this.trackingNumber,
    this.courierName,
    required this.isActive,
    this.adminDescription,
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: _asInt(json['order_id']),
      user: _asNullableInt(json['user']),

      orderNumber: json['order_number']?.toString(),
      customerEmail: json['customer_email']?.toString(),
      customerName: json['customer_name']?.toString(),
      paymentStatus:
    json['payment_status']?.toString().toLowerCase() ?? 'pending',
      totalAmount: _asDouble(json['total_amount']),
      appliedDiscount: _asDouble(json['applied_discount']),
      taxAmount: _asDouble(json['tax_amount']),
      shippingCharge: _asDouble(json['shipping_charge']),
      finalAmount: _asDouble(json['final_amount']),

      coupon: _asNullableInt(json['coupon']),
      couponCode: json['coupon_code']?.toString(),

      razorpayOrderId: json['razorpay_order_id']?.toString(),
      razorpayPaymentId: json['razorpay_payment_id']?.toString(),
      razorpaySignature: json['razorpay_signature']?.toString(),

      orderStatus: json['order_status']?.toString() ?? 'unknown',
      paymentProof: json['payment_proof']?.toString(),
      orderNotes: json['order_notes']?.toString(),

      shippingAddress: json['shipping_address']?.toString(),
      billingAddress: json['billing_address']?.toString(),

      trackingNumber: json['tracking_number']?.toString(),
      courierName: json['courier_name']?.toString(),

      isActive: _asBool(json['is_active']),
      adminDescription: json['admin_description']?.toString(),

      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
      updatedAt: DateTime.tryParse(
        json['updated_at']?.toString() ?? '',
      ),

      items: (json['items'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (item) => OrderItemModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _asNullableInt(dynamic value) {
    if (value == null) return null;
    return _asInt(value);
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static bool _asBool(dynamic value) {
    return value == true ||
        value?.toString().toLowerCase() == 'true' ||
        value?.toString() == '1';
  }
}

// ORDER ITEM MODEL

class OrderItemModel {
  final int orderItemId;
  final int order;
  final int product;

  final String productName;
  final String? productImage;
  final List<String> productImages;

  final int? variant;
  final String? variantName;
  final List<String> variantProductImages;

  final int quantity;
  final double price;
  final double totalPrice;

  final String? itemNotes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderItemModel({
    required this.orderItemId,
    required this.order,
    required this.product,
    required this.productName,
    this.productImage,
    this.productImages = const [],
    this.variant,
    this.variantName,
    this.variantProductImages = const [],
    required this.quantity,
    required this.price,
    required this.totalPrice,
    this.itemNotes,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      orderItemId: OrderModel._asInt(json['order_item_id']),
      order: OrderModel._asInt(json['order']),
      product: OrderModel._asInt(json['product']),

      productName: json['product_name']?.toString() ?? 'Product',
      productImage: json['product_image']?.toString(),
      productImages: _asStringList(json['product_images']),

      variant: OrderModel._asNullableInt(json['variant']),
      variantName: json['variant_name']?.toString(),
      variantProductImages:
          _asStringList(json['variant_product_images']),

      quantity: OrderModel._asInt(json['quantity']),
      price: OrderModel._asDouble(json['price']),
      totalPrice: OrderModel._asDouble(json['total_price']),

      itemNotes: json['item_notes']?.toString(),
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
      updatedAt: DateTime.tryParse(
        json['updated_at']?.toString() ?? '',
      ),
    );
  }

  static List<String> _asStringList(dynamic value) {
    if (value is! List) return [];

    return value
        .where((item) => item != null)
        .map((item) => item.toString())
        .toList();
  }
}

// CREATE ORDER REQUEST MODEL
class CreateOrderRequest {
  final String shippingAddress;
  final String billingAddress;
  final String orderNotes;
  final String? couponCode;

  const CreateOrderRequest({
    required this.shippingAddress,
    required this.billingAddress,
    required this.orderNotes,
    this.couponCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'shipping_address': shippingAddress,
      'billing_address': billingAddress,
      'order_notes': orderNotes,
      if (couponCode != null && couponCode!.trim().isNotEmpty)
        'coupon_code': couponCode!.trim().toUpperCase(),
    };
  }
}

// CANCEL ORDER RESPONSE MODEL

class CancelOrderResponse {
  final String message;
  final int orderId;
  final String? orderNumber;
  final String orderStatus;
  final DateTime? updatedAt;

  const CancelOrderResponse({
    required this.message,
    required this.orderId,
    this.orderNumber,
    required this.orderStatus,
    this.updatedAt,
  });

  factory CancelOrderResponse.fromJson(Map<String, dynamic> json) {
    return CancelOrderResponse(
      message: json['message']?.toString() ?? '',
      orderId: OrderModel._asInt(json['order_id']),
      orderNumber: json['order_number']?.toString(),
      orderStatus: json['order_status']?.toString() ?? '',
      updatedAt: DateTime.tryParse(
        json['updated_at']?.toString() ?? '',
      ),
    );
  }
}
