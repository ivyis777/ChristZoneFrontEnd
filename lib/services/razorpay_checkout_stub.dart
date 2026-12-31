class RazorpayWebCheckout {
  static Future<Map<String, dynamic>> open({
    required String key,
    required int amount,
    required String currency,
    required String orderId,
    String merchantName = 'CHRIST ZONE',
  }) async {
    throw UnsupportedError(
      'Razorpay mobile checkout is not configured yet.',
    );
  }
}