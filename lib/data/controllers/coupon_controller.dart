import 'package:get/get.dart';

import '../models/coupon_model.dart';
import '../models/coupon_response_model.dart';
import '../../services/coupon_service.dart';

class CouponController extends GetxController {
  final CouponService _service;

  CouponController({CouponService? service})
      : _service = service ?? CouponService.instance;

  final RxList<CouponModel> coupons = <CouponModel>[].obs;

  final RxBool isLoadingCoupons = false.obs;
  final RxBool isApplyingCoupon = false.obs;
  final RxBool isRemovingCoupon = false.obs;

  final RxString errorMessage = ''.obs;
  final RxString appliedCouponCode = ''.obs;

  final Rxn<CouponApplyResponse> appliedCoupon = 
      Rxn<CouponApplyResponse>();

  Future<void> fetchCoupons() async {
    isLoadingCoupons.value = true;
    errorMessage.value = '';

    try {
      final result = await _service.getAvailableCoupons();
      coupons.assignAll(result);
    } catch (e) {
      errorMessage.value = _cleanError(e);
    } finally {
      isLoadingCoupons.value = false;
    }
  }

  Future<bool> applyCoupon(String code) async {
    if (isApplyingCoupon.value) return false;

    if (code.trim().isEmpty) {
      errorMessage.value = 'Please enter a coupon code.';
      return false;
    }

    isApplyingCoupon.value = true;
    errorMessage.value = '';

    try {
      final result = await _service.applyCoupon(code);

      appliedCoupon.value = result;
      appliedCouponCode.value = result.couponCode ?? code.trim();

      return true;
    } catch (e) {
      errorMessage.value = _cleanError(e);
      return false;
    } finally {
      isApplyingCoupon.value = false;
    }
  }

  Future<bool> removeCoupon() async {
    if (isRemovingCoupon.value) return false;

    isRemovingCoupon.value = true;
    errorMessage.value = '';

    try {
      await _service.removeCoupon();

      appliedCoupon.value = null;
      appliedCouponCode.value = '';

      return true;
    } catch (e) {
      errorMessage.value = _cleanError(e);
      return false;
    } finally {
      isRemovingCoupon.value = false;
    }
  }

  void clearCouponState() {
    appliedCoupon.value = null;
    appliedCouponCode.value = '';
    errorMessage.value = '';
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}