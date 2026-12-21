class AdminCustomizationEnquiryModel {
  final int enquiryId;
  final int? userId;
  final String? username;
  final String customerName;
  final int productId;
  final String productName;
  final String? productImage;
  final String phone;
  final String email;
  final String comment;
  final String status;
  final DateTime? createdAt;
  final String? quotedPrice;
  final String? adminNotes;

  // Payment information returned by GET admin/customization-enquiries/.
  final int? orderId;
  final String paymentStatus;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? paymentAmount;
  final DateTime? paidAt;

  const AdminCustomizationEnquiryModel({
    required this.enquiryId,
    this.userId,
    this.username,
    required this.customerName,
    required this.productId,
    required this.productName,
    this.productImage,
    required this.phone,
    required this.email,
    required this.comment,
    required this.status,
    this.createdAt,
    this.quotedPrice,
    this.adminNotes,
    this.orderId,
    this.paymentStatus = 'pending',
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paymentAmount,
    this.paidAt,
  });

  factory AdminCustomizationEnquiryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawUserId = json['user_id'];
    final username = _stringOrNull(json['username']);
    final customerName = _stringOrNull(json['customer_name']);

    return AdminCustomizationEnquiryModel(
      enquiryId: _toInt(json['enquiry_id'] ?? json['id']),
      userId: rawUserId == null ? null : _toInt(rawUserId),
      username: username,
      customerName: customerName?.isNotEmpty == true
          ? customerName!
          : (username?.isNotEmpty == true ? username! : 'Customer'),
      productId: _toInt(json['product_id']),
      productName: _stringOrNull(json['product_name']) ?? 'Customised product',
      productImage: _stringOrNull(json['product_image']),
      phone: _stringOrNull(json['phone']) ?? '',
      email: _stringOrNull(json['email']) ?? '',
      comment: _stringOrNull(json['comment']) ?? '',
      status: (_stringOrNull(json['status']) ?? 'pending').toLowerCase(),
      createdAt: _readDate(json['created_at']),
      quotedPrice: _stringOrNull(json['quoted_price']),
      adminNotes: _stringOrNull(json['admin_notes']),
      orderId: _nullableInt(json['order_id']),
      paymentStatus:
          (_stringOrNull(json['payment_status']) ?? 'pending').toLowerCase(),
      razorpayOrderId: _stringOrNull(json['razorpay_order_id']),
      razorpayPaymentId: _stringOrNull(json['razorpay_payment_id']),
      paymentAmount: _stringOrNull(json['payment_amount']),
      paidAt: _readDate(json['paid_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enquiry_id': enquiryId,
      'user_id': userId,
      'username': username,
      'customer_name': customerName,
      'product_id': productId,
      'product_name': productName,
      'product_image': productImage,
      'phone': phone,
      'email': email,
      'comment': comment,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'quoted_price': quotedPrice,
      'admin_notes': adminNotes,
      'order_id': orderId,
      'payment_status': paymentStatus,
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'payment_amount': paymentAmount,
      'paid_at': paidAt?.toIso8601String(),
    };
  }

  bool get hasQuotation {
    final value = quotedPrice?.trim();
    if (value == null || value.isEmpty) return false;
    final amount = double.tryParse(value);
    return amount != null && amount > 0;
  }

  bool get isPaid => paymentStatus.toLowerCase() == 'success';

  String get paymentStatusLabel {
    switch (paymentStatus.toLowerCase()) {
      case 'success':
        return 'Paid';
      case 'failed':
        return 'Payment Failed';
      default:
        return 'Payment Pending';
    }
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _nullableInt(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return _toInt(value);
  }

  static String? _stringOrNull(dynamic value) {
    if (value == null) return null;
    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static DateTime? _readDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return DateTime.tryParse(value.toString())?.toUtc();
  }
}
