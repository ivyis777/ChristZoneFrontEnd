
import 'package:flutter/foundation.dart';

import '../models/cart_model.dart';
import '/services/cart_service.dart';

class CartController extends ChangeNotifier {
  CartController._();

  static final CartController instance = CartController._();

  final CartService _service = CartService.instance;

  CartModel? cart;

  bool isLoading = false;
  bool isAdding = false;
  bool isUpdating = false;
  bool isRemoving = false;

  String? errorMessage;
  String? successMessage;

  // --------------------------------------------------
  // CART GETTERS
  // --------------------------------------------------

  List<CartItemModel> get items => cart?.items ?? [];

  int get totalItems => cart?.totalItems ?? 0;

  int get totalQuantity => cart?.totalQuantity ?? 0;

  double get totalAmount => cart?.totalAmount ?? 0.0;

  bool get isEmpty => items.isEmpty;

  // --------------------------------------------------
  // 1. FETCH CART
  // --------------------------------------------------

  Future<bool> fetchCart() async {
    if (isLoading) return false;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      cart = await _service.getCart();
      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      debugPrint('Fetch Cart Controller Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // 2. ADD PRODUCT
  // --------------------------------------------------

  Future<bool> addToCart({
    required int productId,
    int? variantId,
    int quantity = 1,
  }) async {
    if (isAdding) return false;

    if (productId <= 0 || quantity <= 0) {
      errorMessage = 'Invalid product or quantity.';
      notifyListeners();
      return false;
    }

    isAdding = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      await _service.addToCart(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );

      // Refresh cart to get backend-calculated totals.
      cart = await _service.getCart();

      successMessage = 'Product added to your bag.';
      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      debugPrint('Add Cart Controller Error: $e');
      return false;
    } finally {
      isAdding = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // 3. UPDATE QUANTITY
  // --------------------------------------------------

  Future<bool> updateQuantity({
    required int cartId,
    required int quantity,
  }) async {
    if (isUpdating) return false;

    if (cartId <= 0 || quantity <= 0) {
      errorMessage = 'Invalid cart item or quantity.';
      notifyListeners();
      return false;
    }

    isUpdating = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.updateCartQuantity(
        cartId: cartId,
        quantity: quantity,
      );

      // Refresh backend totals and cart items.
      cart = await _service.getCart();

      successMessage = 'Cart quantity updated.';
      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      debugPrint('Update Cart Controller Error: $e');
      return false;
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // 4. REMOVE CART ITEM
  // --------------------------------------------------

  Future<bool> removeCartItem({
    required int cartId,
  }) async {
    if (isRemoving) return false;

    if (cartId <= 0) {
      errorMessage = 'Invalid cart item.';
      notifyListeners();
      return false;
    }

    isRemoving = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.removeCartItem(cartId: cartId);

      // Refresh cart after removal.
      cart = await _service.getCart();

      successMessage = 'Product removed from your bag.';
      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      debugPrint('Remove Cart Controller Error: $e');
      return false;
    } finally {
      isRemoving = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // CLEAR MESSAGES
  // --------------------------------------------------

  void clearMessages() {
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
