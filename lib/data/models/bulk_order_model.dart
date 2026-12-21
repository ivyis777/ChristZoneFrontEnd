class BulkOrderProductModel {
  final int id;
  final String name;
  final String category;
  final String description;
  final String? imageUrl;
  final int? minimumBulkQuantity;
  final bool isCustomizable;

  const BulkOrderProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.imageUrl,
    this.minimumBulkQuantity,
    this.isCustomizable = false,
  });

  int get minimumQuantity => minimumBulkQuantity ?? 5;

  factory BulkOrderProductModel.fromJson(Map<String, dynamic> json) {
    final rawId =
        json['id'] ?? json['storeproduct_id'] ?? json['product_id'];
    final rawName =
        json['name'] ?? json['title'] ?? json['product_name'];
    final rawCategory = json['category'];

    final category = rawCategory is Map
        ? (rawCategory['name'] ?? rawCategory['title'] ?? 'Other')
        : (rawCategory ?? 'Other');

    final rawImage = json['image_url'] ??
        json['image'] ??
        json['product_image'] ??
        json['thumbnail'];

    return BulkOrderProductModel(
      id: _asInt(rawId) ?? 0,
      name: (rawName ?? '').toString(),
      category: category.toString(),
      description:
          (json['description'] ?? json['short_description'] ?? '')
              .toString(),
      imageUrl: rawImage == null || rawImage.toString().isEmpty
          ? null
          : rawImage.toString(),
      minimumBulkQuantity: _asInt(json['minimum_bulk_quantity']),
      isCustomizable: _asBool(json['is_customizable']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'image_url': imageUrl,
        'minimum_bulk_quantity': minimumBulkQuantity,
        'is_customizable': isCustomizable,
      };

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }
}

class BulkOrderEnquiryItemModel {
  final int productId;
  final String productName;
  final String? productImage;
  final int quantity;

  const BulkOrderEnquiryItemModel({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
  });

  // This item model is used locally to build the POST payload.
  // The backend expects product_ids and product_quantities at the
  // enquiry level, not a products array.
}

class BulkOrderEnquiryModel {
  final List<BulkOrderEnquiryItemModel> products;
  final String phone;
  final String email;
  final String comment;
  final String name;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;

  const BulkOrderEnquiryModel({
    required this.products,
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
        'product_ids':
            products.map((item) => item.productId).toList(),
        'product_quantities': {
          for (final item in products)
            item.productId.toString(): item.quantity,
        },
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

class BulkOrderEnquiryResponse {
  final String message;

  const BulkOrderEnquiryResponse({required this.message});

  factory BulkOrderEnquiryResponse.fromJson(
    Map<String, dynamic> json,
  ) =>
      BulkOrderEnquiryResponse(
        message: (json['message'] ??
                'Your enquiry was submitted successfully.')
            .toString(),
      );
}

class MyBulkOrderProduct {
  final int productId;
  final String productName;
  final String? productImage;
  final int? quantity;

  const MyBulkOrderProduct({
    required this.productId,
    required this.productName,
    this.productImage,
    this.quantity,
  });

  factory MyBulkOrderProduct.fromJson(Map<String, dynamic> json) {
    final image = json['product_image'];

    return MyBulkOrderProduct(
      productId: _readInt(json['product_id']) ?? 0,
      productName: (json['product_name'] ?? '').toString(),
      productImage: image == null || image.toString().trim().isEmpty
          ? null
          : image.toString(),
      quantity: _readInt(json['quantity']),
    );
  }
}

class MyBulkOrderEnquiryModel {
  final int enquiryId;
  final List<MyBulkOrderProduct> products;

  final String name;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final String comment;
  final String status;

  final String? referenceImage;
  final String? adminNotes;
  final double? quotedPrice;

  // Payment details returned by the customer bulk-enquiry API.
  final String paymentStatus;
  final int? orderId;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final double? paymentAmount;
  final DateTime? paidAt;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MyBulkOrderEnquiryModel({
    required this.enquiryId,
    required this.products,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.comment,
    required this.referenceImage,
    required this.quotedPrice,
    required this.adminNotes,
    required this.status,
    this.paymentStatus = 'pending',
    this.orderId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paymentAmount,
    this.paidAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MyBulkOrderEnquiryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawProducts = json['products'];
    final rawPrice = json['quoted_price'];

    return MyBulkOrderEnquiryModel(
      enquiryId: _readInt(json['enquiry_id']) ?? 0,
      products: rawProducts is List
          ? rawProducts
              .whereType<Map>()
              .map(
                (item) => MyBulkOrderProduct.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : const [],
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      referenceImage: json['reference_image']?.toString(),
      quotedPrice: rawPrice == null
          ? null
          : double.tryParse(rawPrice.toString()),
      adminNotes: json['admin_notes']?.toString(),
      status: (json['status'] ?? 'pending').toString(),
      paymentStatus: (json['payment_status'] ?? 'pending').toString(),
      orderId: _readInt(json['order_id']),
      razorpayOrderId: json['razorpay_order_id']?.toString(),
      razorpayPaymentId: json['razorpay_payment_id']?.toString(),
      paymentAmount: json['payment_amount'] == null
          ? null
          : double.tryParse(json['payment_amount'].toString()),
      paidAt: DateTime.tryParse(
        (json['paid_at'] ?? '').toString(),
      )?.toLocal(),
      createdAt: DateTime.tryParse(
        (json['created_at'] ?? '').toString(),
      )?.toLocal(),
      updatedAt: DateTime.tryParse(
        (json['updated_at'] ?? '').toString(),
      )?.toLocal(),
    );
  }
}

// ADMIN BULK ORDER MODELS

class AdminBulkOrderProductModel {
  final int productId;
  final String productName;
  final String? productImage;
  final int quantity;

  const AdminBulkOrderProductModel({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
  });

  factory AdminBulkOrderProductModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawImage = json['product_image'];
    final rawImages = json['product_images'];

    String? image;

    if (rawImage != null && rawImage.toString().trim().isNotEmpty) {
      image = rawImage.toString();
    } else if (rawImages is List && rawImages.isNotEmpty) {
      final firstImage = rawImages.first;

      if (firstImage is Map) {
        final value = firstImage['image'] ??
            firstImage['image_url'] ??
            firstImage['url'];
        if (value != null && value.toString().trim().isNotEmpty) {
          image = value.toString();
        }
      } else if (firstImage != null &&
          firstImage.toString().trim().isNotEmpty) {
        image = firstImage.toString();
      }
    }

    return AdminBulkOrderProductModel(
      productId: _readInt(json['product_id']) ?? 0,
      productName: (json['product_name'] ?? '').toString(),
      productImage: image,
      quantity: _readInt(json['quantity']) ?? 0,
    );
  }
}

class AdminBulkOrderEnquiryModel {
  final int enquiryId;
  final int userId;
  final String username;
  final List<AdminBulkOrderProductModel> products;

  final String name;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final String comment;

  final String? referenceImage;
  final String status;
  final String? adminNotes;
  final double? quotedPrice;

  // Payment details returned by the admin bulk-enquiry API.
  final String paymentStatus;
  final int? orderId;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final double? paymentAmount;
  final DateTime? paidAt;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminBulkOrderEnquiryModel({
    required this.enquiryId,
    required this.userId,
    required this.username,
    required this.products,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.comment,
    this.referenceImage,
    required this.status,
    this.adminNotes,
    this.quotedPrice,
    this.paymentStatus = 'pending',
    this.orderId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paymentAmount,
    this.paidAt,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminBulkOrderEnquiryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawProducts = json['products'];
    final rawPrice = json['quoted_price'];

    return AdminBulkOrderEnquiryModel(
      enquiryId: _readInt(json['enquiry_id']) ?? 0,
      userId: _readInt(json['user_id']) ?? 0,
      username: (json['username'] ?? '').toString(),
      products: rawProducts is List
          ? rawProducts
              .whereType<Map>()
              .map(
                (item) => AdminBulkOrderProductModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : const [],
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      referenceImage: json['reference_image']?.toString(),
      status: (json['status'] ?? 'pending').toString(),
      adminNotes: json['admin_notes']?.toString(),
      quotedPrice: rawPrice == null
          ? null
          : double.tryParse(rawPrice.toString()),
      paymentStatus: (json['payment_status'] ?? 'pending').toString(),
      orderId: _readInt(json['order_id']),
      razorpayOrderId: json['razorpay_order_id']?.toString(),
      razorpayPaymentId: json['razorpay_payment_id']?.toString(),
      paymentAmount: json['payment_amount'] == null
          ? null
          : double.tryParse(json['payment_amount'].toString()),
      paidAt: DateTime.tryParse(
        (json['paid_at'] ?? '').toString(),
      )?.toLocal(),
      createdAt: DateTime.tryParse(
        (json['created_at'] ?? '').toString(),
      )?.toLocal(),
      updatedAt: DateTime.tryParse(
        (json['updated_at'] ?? '').toString(),
      )?.toLocal(),
    );
  }
}
// SHARED HELPER
int? _readInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}
