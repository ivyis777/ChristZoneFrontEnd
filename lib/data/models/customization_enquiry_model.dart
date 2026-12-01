/// Request model for POST /api/store/customization-enquiry/.
class CustomizationEnquiryModel {
  final int productId;
  final String phone;
  final String email;
  final String comment;
  final String name;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;

  const CustomizationEnquiryModel({
    required this.productId,
    required this.phone,
    required this.email,
    required this.comment,
    this.name = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.pincode = '',
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'phone': phone,
        'email': email,
        'comment': comment,
        'name': name,
        'address': address,
        'city': city,
        'state': state,
        'country': country,
        'pincode': pincode,
      };
}

/// Response from submitting a customization enquiry.
class CustomizationEnquiryResponse {
  final bool success;
  final String message;
  final Map<String, dynamic> raw;

  const CustomizationEnquiryResponse({
    required this.success,
    required this.message,
    this.raw = const {},
  });

  factory CustomizationEnquiryResponse.fromJson(
    Map<String, dynamic> json, {
    required bool requestSucceeded,
  }) {
    final message = json['message'] ?? json['detail'];

    return CustomizationEnquiryResponse(
      success: requestSucceeded && json['success'] != false,
      message: message?.toString() ??
          (requestSucceeded
              ? 'Your customization enquiry was submitted successfully.'
              : 'Unable to submit customization enquiry.'),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

/// One customization enquiry belonging to the logged-in customer.
class CustomerCustomizationEnquiry {
  final int enquiryId;
  final int productId;
  final int? orderId;

  final String? name;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;

  final String productName;
  final String? productImage;
  final String comment;
  final String? adminNotes;
  final double? quotedPrice;
  final String status;

  // Payment information returned by the backend.
  final String paymentStatus;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final double? paymentAmount;
  final DateTime? paidAt;

  final DateTime? createdAt;

  const CustomerCustomizationEnquiry({
    required this.enquiryId,
    required this.productId,
    this.orderId,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.productName,
    this.productImage,
    required this.comment,
    this.adminNotes,
    this.quotedPrice,
    required this.status,
    this.paymentStatus = 'pending',
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paymentAmount,
    this.paidAt,
    this.createdAt,
  });

  bool get hasQuotation => quotedPrice != null;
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

  factory CustomerCustomizationEnquiry.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerCustomizationEnquiry(
      enquiryId: _readInt(json['enquiry_id']),
      productId: _readInt(json['product_id']),
      orderId: _readNullableInt(json['order_id']),
      name: _readNullableString(json['name']),
      phone: _readNullableString(json['phone']),
      email: _readNullableString(json['email']),
      address: _readNullableString(json['address']),
      city: _readNullableString(json['city']),
      state: _readNullableString(json['state']),
      country: _readNullableString(json['country']),
      pincode: _readNullableString(json['pincode']),
      productName: json['product_name']?.toString() ?? 'Customized product',
      productImage: _readNullableString(json['product_image']),
      comment: json['comment']?.toString() ?? '',
      adminNotes: _readNullableString(json['admin_notes']),
      quotedPrice: _readNullableDouble(json['quoted_price']),
      status: json['status']?.toString() ?? 'pending',
      paymentStatus:
          (json['payment_status']?.toString() ?? 'pending').toLowerCase(),
      razorpayOrderId: _readNullableString(json['razorpay_order_id']),
      razorpayPaymentId: _readNullableString(json['razorpay_payment_id']),
      paymentAmount: _readNullableDouble(json['payment_amount']),
      paidAt: _readDate(json['paid_at']),
      createdAt: _readDate(json['created_at']),
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _readNullableInt(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return _readInt(value);
  }

  static double? _readNullableDouble(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return double.tryParse(value.toString());
  }

  static String? _readNullableString(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return value.toString();
  }

  static DateTime? _readDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    return DateTime.tryParse(value.toString())?.toUtc();
  }
}
