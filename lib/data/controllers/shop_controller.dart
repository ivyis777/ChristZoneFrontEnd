
import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '/services/shop_service.dart';

class ShopController extends ChangeNotifier {
  ShopController({ShopService? service})
      : _service = service ?? ShopService(),
        _ownsService = service == null;

  final ShopService _service;
  final bool _ownsService;

  // PRODUCTS
  List<ProductModel> allProducts = [];
  List<ProductModel> filteredProducts = [];

  // CATEGORIES
  List<CategoryModel> categories = [];

  // LOADING STATES
  bool isLoading = false;
  bool isCategoriesLoading = false;

  String? error;
  String? categoryError;

  // FILTER STATES
  String searchText = '';
  String selectedFilter = 'All';
  int? selectedCategoryId;
  String selectedSort = 'Featured';
  bool featuredOnly = false;

  bool _disposed = false;

  // FETCH PRODUCTS
  Future<void> fetchProducts() async {
    isLoading = true;
    error = null;
    _notify();

    try {
      allProducts = await _service.fetchProducts();
      applyFilters();
    } catch (e) {
      error = e.toString();
      allProducts = [];
      filteredProducts = [];
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // FETCH CATEGORIES
  Future<void> fetchCategories() async {
    isCategoriesLoading = true;
    categoryError = null;
    _notify();

    try {
      categories = await _service.fetchCategories();
      applyFilters();
    } catch (e) {
      categoryError = e.toString();
      categories = [];
    } finally {
      isCategoriesLoading = false;
      _notify();
    }
  }

  // LOAD PRODUCTS AND CATEGORIES
  Future<void> loadShopData() async {
    await Future.wait([
      fetchProducts(),
      fetchCategories(),
    ]);
  }

  // REFRESH SHOP
  Future<void> refreshProducts() async {
    await loadShopData();
  }

  // SELECT SHOP FILTER
  void setFilter(String filter) {
    selectedFilter = filter;
    selectedCategoryId = null;
    applyFilters();
  }

  // SEARCH
  void setSearch(String value) {
    searchText = value;
    applyFilters();
  }

  // CATEGORY FILTER BY ID
  void setCategory(int? categoryId) {
    selectedCategoryId = categoryId;

    if (categoryId == null) {
      selectedFilter = 'All';
    } else {
      final matching = categories.where(
        (category) => category.id == categoryId,
      );

      if (matching.isNotEmpty) {
        selectedFilter = matching.first.name;
      }
    }

    applyFilters();
  }

  // SORT
  void setSort(String value) {
    selectedSort = value;
    applyFilters();
  }

  // FEATURED FILTER
  void setFeaturedOnly(bool value) {
    featuredOnly = value;
    applyFilters();
  }

  // APPLY FILTERS
  void applyFilters() {
    var result = allProducts.where((product) {
      return product.isActive && product.isShop == true;
    }).toList();

    // PREMIUM FILTER
    if (selectedFilter.toLowerCase() == 'premium') {
      result = result.where((product) {
        return product.name.toLowerCase().contains('premium');
      }).toList();
    }

    // EXECUTIVE FILTER
    else if (selectedFilter.toLowerCase() == 'executive') {
      result = result.where((product) {
        return product.name.toLowerCase().contains('executive');
      }).toList();
    }

    // CUSTOMISED FILTER
    else if (selectedFilter.toLowerCase() == 'customised') {
      result = result.where((product) {
        return product.isCustomizable == true;
      }).toList();
    }

    // BACKEND CATEGORY FILTER
    else if (selectedFilter.toLowerCase() != 'all') {
      final matchingCategories = categories.where(
        (category) =>
            category.name.toLowerCase() ==
            selectedFilter.toLowerCase(),
      );

      if (matchingCategories.isNotEmpty) {
        final categoryId = matchingCategories.first.id;

        result = result.where((product) {
          return product.categoryId == categoryId;
        }).toList();
      } else {
        result = [];
      }
    }

    // SEARCH
    if (searchText.trim().isNotEmpty) {
      final query = searchText.trim().toLowerCase();

      result = result.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.shortDescription.toLowerCase().contains(query);
      }).toList();
    }

    // FEATURED
    if (featuredOnly) {
      result = result.where((product) {
        return product.isFeatured;
      }).toList();
    }

    // SORT
    switch (selectedSort) {
      case 'Price: Low to High':
        result.sort(
          (a, b) => a.displayPrice.compareTo(b.displayPrice),
        );
        break;

      case 'Price: High to Low':
        result.sort(
          (a, b) => b.displayPrice.compareTo(a.displayPrice),
        );
        break;

      case 'Name: A to Z':
        result.sort(
          (a, b) => a.name.compareTo(b.name),
        );
        break;

      case 'Featured':
      default:
        result.sort(
          (a, b) => (b.isFeatured ? 1 : 0)
              .compareTo(a.isFeatured ? 1 : 0),
        );
    }

    filteredProducts = result;
    _notify();
  }

  // CLEAR FILTERS
  void clearFilters() {
    searchText = '';
    selectedFilter = 'All';
    selectedCategoryId = null;
    selectedSort = 'Featured';
    featuredOnly = false;

    applyFilters();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    if (_ownsService) {
      _service.dispose();
    }

    super.dispose();
  }
}
