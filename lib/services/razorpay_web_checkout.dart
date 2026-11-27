
import 'dart:convert';
import 'dart:js_interop';

@JS('openRazorpayCheckout')
external JSPromise<JSString> _openRazorpayCheckout(
  String key,
  int amount,
  String currency,
  String orderId,
  String merchantName,
);

class RazorpayWebCheckout {
  static Future<Map<String, dynamic>> open({
    required String key,
    required int amount,
    required String currency,
    required String orderId,
    String merchantName = 'CHRIST ZONE',
  }) async {
    final result = await _openRazorpayCheckout(
      key,
      amount,
      currency,
      orderId,
      merchantName,
    ).toDart;

    final decoded = jsonDecode(result.toDart);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid Razorpay checkout response.');
    }

    return decoded;
  }
}
