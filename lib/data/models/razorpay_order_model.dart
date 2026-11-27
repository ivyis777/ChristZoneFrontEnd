
class RazorpayOrderModel {
  final int orderId;
  final String razorpayOrderId;
  final String razorpayKeyId;
  final int amount;
  final String currency;

  RazorpayOrderModel({
    required this.orderId,
    required this.razorpayOrderId,
    required this.razorpayKeyId,
    required this.amount,
    required this.currency,
  });

  factory RazorpayOrderModel.fromJson(Map<String, dynamic> json) {
    return RazorpayOrderModel(
      orderId: json['order_id'] ?? 0,
      razorpayOrderId: json['razorpay_order_id'] ?? '',
      razorpayKeyId: json['razorpay_key_id'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? 'INR',
    );
  }
}
