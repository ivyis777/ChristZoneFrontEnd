
import 'package:get/get.dart';

import '../models/razorpay_verify_model.dart';
import '../../services/razorpay_verify_service.dart';

class RazorpayVerifyController extends GetxController {
  final RazorpayVerifyService _service;

  RazorpayVerifyController({
    RazorpayVerifyService? service,
  }) : _service = service ?? RazorpayVerifyService.instance;

  // PAYMENT VERIFICATION STATE

  final RxBool isVerifying = false.obs;

  final RxString errorMessage = ''.obs;

  final Rxn<RazorpayVerifyModel> verificationResult =
      Rxn<RazorpayVerifyModel>();

  // ============================================
  // VERIFY PAYMENT
  // ============================================

  Future<bool> verifyPayment({
    required int orderId,
    required String paymentId,
    required String signature,
    String? paymentType,
  }) async {
    if (isVerifying.value) return false;

    isVerifying.value = true;
    errorMessage.value = '';
    verificationResult.value = null;

    try {
      final result = await _service.verifyPayment(
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
        paymentType: paymentType,
      );

      verificationResult.value = result;

      return result.isPaymentSuccessful;
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      isVerifying.value = false;
    }
  }

  // ============================================
  // CLEAR VERIFICATION DATA
  // ============================================

  void clearVerificationData() {
    verificationResult.value = null;
    errorMessage.value = '';
  }
}
