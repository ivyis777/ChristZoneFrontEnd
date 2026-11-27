
class RazorpayVerifyModel {
  final String message;
  final int orderId;
  final String orderStatus;
  final String? paymentStatus;

  RazorpayVerifyModel({
    required this.message,
    required this.orderId,
    required this.orderStatus,
    this.paymentStatus,
  });

  bool get isPaymentSuccessful =>
      orderStatus.toLowerCase() == 'paid' &&
      (paymentStatus == null ||
          paymentStatus!.toLowerCase() == 'success');

  factory RazorpayVerifyModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return RazorpayVerifyModel(
      message: json['message']?.toString() ?? '',
      orderId: json['order_id'] ?? 0,
      orderStatus: json['order_status']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString(),
    );
  }
}
