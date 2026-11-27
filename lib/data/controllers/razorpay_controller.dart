
import 'package:get/get.dart';

import '../models/razorpay_order_model.dart';
import '/services/razorpay_service.dart';

class RazorpayController extends GetxController {
  final RazorpayService _service;

  RazorpayController({RazorpayService? service})
      : _service = service ?? RazorpayService.instance;

  // CREATE RAZORPAY ORDER

  final RxBool isCreatingPaymentOrder = false.obs;

  final RxString errorMessage = ''.obs;

  final Rxn<RazorpayOrderModel> razorpayOrder =
      Rxn<RazorpayOrderModel>();

  // ============================================
  // CREATE RAZORPAY ORDER
  // ============================================

  Future<bool> createPaymentOrder(
    int orderId, {
    String? paymentType,
  }) async {
    if (isCreatingPaymentOrder.value) return false;

    isCreatingPaymentOrder.value = true;
    errorMessage.value = '';
    razorpayOrder.value = null;

    try {
      final result = await _service.createRazorpayOrder(
        orderId,
        paymentType: paymentType,
      );

      razorpayOrder.value = result;

      return true;
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      isCreatingPaymentOrder.value = false;
    }
  }

  // ============================================
  // CLEAR PAYMENT ORDER DATA
  // ============================================

  void clearPaymentData() {
    razorpayOrder.value = null;
    errorMessage.value = '';
  }
}
