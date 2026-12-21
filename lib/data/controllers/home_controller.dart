
import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/promotion_model.dart';
import '../../services/home_service.dart';

class HomeController extends ChangeNotifier {
  HomeController({HomeService? service})
      : _service = service ?? HomeService(),
        _ownsService = service == null;

  final HomeService _service;
  final bool _ownsService;

  // --------------------------------------------------
  // HOME DATA
  // --------------------------------------------------

  List<CategoryModel> categories = [];
  List<ProductModel> featuredProducts = [];
  List<PromotionModel> promotions = [];

  // --------------------------------------------------
  // LOADING STATES
  // --------------------------------------------------

  bool isCategoriesLoading = false;
  bool isProductsLoading = false;
  bool isPromotionsLoading = false;

  // --------------------------------------------------
  // ERROR STATES
  // --------------------------------------------------

  String? categoryError;
  String? productError;
  String? promotionError;

  bool _disposed = false;

  // --------------------------------------------------
  // LOAD ALL HOME DATA
  // --------------------------------------------------

  Future<void> loadHomeData() async {
    await Future.wait([
      fetchCategories(),
      fetchFeaturedProducts(),
      fetchPromotions(),
    ]);
  }

  // --------------------------------------------------
  // FETCH CATEGORIES
  // --------------------------------------------------

  Future<void> fetchCategories() async {
    isCategoriesLoading = true;
    categoryError = null;

    if (!_disposed) notifyListeners();

    try {
      categories = await _service.fetchCategories();
    } catch (error) {
      categoryError = error.toString();
    } finally {
      isCategoriesLoading = false;

      if (!_disposed) notifyListeners();
    }
  }

  // --------------------------------------------------
  // FETCH FEATURED PRODUCTS
  // --------------------------------------------------

  Future<void> fetchFeaturedProducts() async {
    isProductsLoading = true;
    productError = null;

    if (!_disposed) notifyListeners();

    try {
      featuredProducts = await _service.fetchFeaturedProducts();
    } catch (error) {
      productError = error.toString();
    } finally {
      isProductsLoading = false;

      if (!_disposed) notifyListeners();
    }
  }

  // --------------------------------------------------
  // FETCH PROMOTIONS
  // --------------------------------------------------

  Future<void> fetchPromotions() async {
    isPromotionsLoading = true;
    promotionError = null;

    if (!_disposed) notifyListeners();

    try {
      final result = await _service.fetchPromotions();

      promotions = result
          .where((promotion) => promotion.status)
          .toList();
    } catch (error) {
      promotionError = error.toString();
    } finally {
      isPromotionsLoading = false;

      if (!_disposed) notifyListeners();
    }
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _disposed = true;

    if (_ownsService) {
      _service.dispose();
    }

    super.dispose();
  }
}
