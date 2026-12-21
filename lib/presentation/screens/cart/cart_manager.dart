import 'package:flutter/foundation.dart';
import '../product/product_details_page.dart';

class CartEntry {
  CartEntry({
    required this.product,
    required this.selectedColor,
    required this.selectedSize,
    this.quantity = 1,
  });

  final ShopProduct product;
  final String selectedColor;
  final String selectedSize;
  int quantity;

  int get lineTotal => product.price * quantity;
}

class CartManager extends ChangeNotifier {
  CartManager._();

  static final CartManager instance = CartManager._();

  final List<CartEntry> _items = [];

  List<CartEntry> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);

  // Free shipping threshold and delivery fee are demo values. Adjust before launch.
  int get shippingCharge => _items.isEmpty || subtotal >= 1999 ? 0 : 99;

  int get total => subtotal + shippingCharge;

  void addProduct({
    required ShopProduct product,
    required String selectedColor,
    required String selectedSize,
    int quantity = 1,
  }) {
    final index = _items.indexWhere(
      (item) =>
          item.product.name == product.name &&
          item.selectedColor == selectedColor &&
          item.selectedSize == selectedSize,
    );

    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(
        CartEntry(
          product: product,
          selectedColor: selectedColor,
          selectedSize: selectedSize,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(CartEntry entry, int quantity) {
    if (!_items.contains(entry)) return;
    if (quantity <= 0) {
      remove(entry);
      return;
    }
    entry.quantity = quantity;
    notifyListeners();
  }

  void remove(CartEntry entry) {
    _items.remove(entry);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
 }
