class CouponModel {
  final int couponId;
  final String code;
  final String description;
  final String discountType;
  final double discountValue;
  final String? couponImage;
  final double minPurchaseAmount;
  final double? maxDiscountAmount;
  final DateTime? validUntil;
  final String cityApplicability;
  final String? applicableCity;

  CouponModel({
    required this.couponId,
    required this.code,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.couponImage,
    required this.minPurchaseAmount,
    this.maxDiscountAmount,
    this.validUntil,
    required this.cityApplicability,
    this.applicableCity,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      couponId: int.tryParse('${json['coupon_id'] ?? 0}') ?? 0,
      code: json['code']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      discountType: json['discount_type']?.toString() ?? '',
      discountValue:
          double.tryParse('${json['discount_value'] ?? 0}') ?? 0,
      couponImage: json['coupon_image']?.toString(),
      minPurchaseAmount:
          double.tryParse('${json['min_purchase_amount'] ?? 0}') ?? 0,
      maxDiscountAmount: json['max_discount_amount'] == null
          ? null
          : double.tryParse('${json['max_discount_amount']}'),
      validUntil: DateTime.tryParse(
        json['valid_until']?.toString() ?? '',
      ),
      cityApplicability:
          json['city_applicability']?.toString() ?? 'all',
      applicableCity: json['applicable_city']?.toString(),
    );
  }

  String get discountLabel {
    if (discountType == 'percentage') {
      return '${discountValue.toStringAsFixed(0)}% OFF';
    }

    return '₹${discountValue.toStringAsFixed(0)} OFF';
  }
}