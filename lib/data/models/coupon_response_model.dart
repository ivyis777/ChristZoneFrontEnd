class CouponApplyResponse {
  final bool success;
  final String message;
  final int? couponId;
  final String? couponCode;
  final double totalAmount;
  final double eligibleAmount;
  final double appliedDiscount;
  final double finalAmount;

  CouponApplyResponse({
    required this.success,
    required this.message,
    this.couponId,
    this.couponCode,
    required this.totalAmount,
    required this.eligibleAmount,
    required this.appliedDiscount,
    required this.finalAmount,
  });

  factory CouponApplyResponse.fromJson(Map<String, dynamic> json) {
    double amount(dynamic value) =>
        double.tryParse(value?.toString() ?? '') ?? 0;

    return CouponApplyResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      couponId: int.tryParse('${json['coupon_id'] ?? ''}'),
      couponCode: json['coupon_code']?.toString(),
      totalAmount: amount(json['total_amount']),
      eligibleAmount: amount(json['eligible_amount']),
      appliedDiscount: amount(json['applied_discount']),
      finalAmount: amount(json['final_amount']),
    );
  }
}