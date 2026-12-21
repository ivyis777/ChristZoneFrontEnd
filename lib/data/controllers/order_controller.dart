import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../models/order_model.dart';
import '../../services/order_service.dart';

class OrderController extends GetxController {
  final OrderService _service;

  OrderController({OrderService? service})
      : _service = service ?? OrderService.instance;

  // ORDER LIST
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;

  // ORDER DETAILS
  final Rxn<OrderModel> selectedOrder = Rxn<OrderModel>();
  final RxBool isDetailsLoading = false.obs;
  final RxString detailsError = ''.obs;

  // CREATE ORDER
  final RxBool isCreatingOrder = false.obs;
  final RxString createOrderError = ''.obs;
  final Rxn<OrderModel> createdOrder = Rxn<OrderModel>();

  // CANCEL ORDER
  final RxBool isCancellingOrder = false.obs;
  final RxString cancelOrderError = ''.obs;
  final Rxn<CancelOrderResponse> cancelResponse =
      Rxn<CancelOrderResponse>();

  Future<void> fetchOrders() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.getOrders();
      orders.assignAll(result);
    } catch (e) {
      errorMessage.value = _cleanError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshOrders() async {
    isRefreshing.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.getOrders();
      orders.assignAll(result);
    } catch (e) {
      errorMessage.value = _cleanError(e);
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> fetchOrderDetails(int orderId) async {
    isDetailsLoading.value = true;
    detailsError.value = '';
    selectedOrder.value = null;
    try {
      selectedOrder.value = await _service.getOrderDetails(orderId);
    } catch (e) {
      detailsError.value = _cleanError(e);
    } finally {
      isDetailsLoading.value = false;
    }
  }

  Future<bool> createOrder(CreateOrderRequest request) async {
  if (isCreatingOrder.value) return false;

  isCreatingOrder.value = true;
  createOrderError.value = '';
  createdOrder.value = null;

  try {
    final result = await _service.createOrder(request);
    createdOrder.value = result;

    // Refresh order history after successful creation.
    await fetchOrders();

    return true;
  } catch (e) {
    createOrderError.value = _cleanError(e);
    return false;
  } finally {
    isCreatingOrder.value = false;
  }
}

  Future<bool> cancelOrder(int orderId) async {
    if (isCancellingOrder.value) return false;

    isCancellingOrder.value = true;
    cancelOrderError.value = '';
    cancelResponse.value = null;

    try {
      final result = await _service.cancelOrder(orderId);
      cancelResponse.value = result;

      final currentOrder = selectedOrder.value;
      if (currentOrder != null && currentOrder.orderId == orderId) {
        await fetchOrderDetails(orderId);
      }

      await fetchOrders();
      return true;
    } catch (e) {
      cancelOrderError.value = _cleanError(e);
      return false;
    } finally {
      isCancellingOrder.value = false;
    }
  }

  OrderModel? findOrderById(int orderId) {
    return orders.firstWhereOrNull((order) => order.orderId == orderId);
  }

  void clearSelectedOrder() {
    selectedOrder.value = null;
    detailsError.value = '';
  }

  void clearErrors() {
    errorMessage.value = '';
    detailsError.value = '';
    createOrderError.value = '';
    cancelOrderError.value = '';
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> retryOrders() async => fetchOrders();

  Future<void> retryOrderDetails(int orderId) async =>
      fetchOrderDetails(orderId);
}
