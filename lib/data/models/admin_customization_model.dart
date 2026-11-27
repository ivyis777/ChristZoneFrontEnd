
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
  });

  factory AdminCustomizationEnquiryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawUserId = json['user_id'];
    final rawEnquiryId = json['enquiry_id'] ?? json['id'];
    final rawProductId = json['product_id'];
    final rawCreatedAt = json['created_at'];

    final username = _stringOrNull(json['username']);
    final customerName = _stringOrNull(json['customer_name']);

    return AdminCustomizationEnquiryModel(
      enquiryId: _toInt(rawEnquiryId),
      userId: rawUserId == null ? null : _toInt(rawUserId),
      username: username,
      customerName: customerName?.isNotEmpty == true
          ? customerName!
          : (username?.isNotEmpty == true ? username! : 'Customer'),
      productId: _toInt(rawProductId),
      productName: _stringOrNull(json['product_name']) ?? 'Customised product',
      productImage: _stringOrNull(json['product_image']),
      phone: _stringOrNull(json['phone']) ?? '',
      email: _stringOrNull(json['email']) ?? '',
      comment: _stringOrNull(json['comment']) ?? '',
      status: (_stringOrNull(json['status']) ?? 'pending').toLowerCase(),
      createdAt: rawCreatedAt == null
          ? null
          : DateTime.tryParse(rawCreatedAt.toString())?.toLocal(),
      quotedPrice: _stringOrNull(json['quoted_price']),
      adminNotes: _stringOrNull(json['admin_notes']),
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
    };
  }

  bool get hasQuotation {
    final value = quotedPrice?.trim();
    if (value == null || value.isEmpty) return false;

    final amount = double.tryParse(value);
    return amount != null && amount > 0;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _stringOrNull(dynamic value) {
    if (value == null) return null;
    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }
}
