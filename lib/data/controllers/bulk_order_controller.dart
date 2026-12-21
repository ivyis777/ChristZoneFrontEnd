
// import 'package:flutter/foundation.dart';

// import '../models/bulk_order_model.dart';
// import '../../services/bulk_order_service.dart';

// class BulkOrderController extends ChangeNotifier {
//   BulkOrderController._();

//   static final BulkOrderController instance = BulkOrderController._();

//   final BulkOrderService _service = BulkOrderService();

//   // ============================================
//   // CUSTOMER-SIDE DATA
//   // ============================================

//   List<BulkOrderProductModel> _products = [];
//   List<MyBulkOrderEnquiryModel> _myEnquiries = [];

//   bool _isLoading = false;
//   bool _isSubmitting = false;
//   bool _isLoadingMyEnquiries = false;

//   String? _errorMessage;
//   String? _successMessage;
//   String? _myEnquiriesError;

//   // ============================================
//   // ADMIN-SIDE DATA
//   // ============================================

//   List<AdminBulkOrderEnquiryModel> _adminEnquiries = [];

//   bool _isLoadingAdminEnquiries = false;
//   bool _isUpdatingBulkPrice = false;
//   bool _isUpdatingBulkNotes = false;

//   String? _adminEnquiriesError;
//   String? _adminUpdateError;
//   String? _adminUpdateSuccess;

//   // ============================================
//   // CUSTOMER GETTERS
//   // ============================================

//   List<BulkOrderProductModel> get products =>
//       List.unmodifiable(_products);

//   List<MyBulkOrderEnquiryModel> get myEnquiries =>
//       List.unmodifiable(_myEnquiries);

//   bool get isLoading => _isLoading;
//   bool get isLoadingProducts => _isLoading;
//   bool get isSubmitting => _isSubmitting;
//   bool get isLoadingMyEnquiries => _isLoadingMyEnquiries;

//   String? get errorMessage => _errorMessage;
//   String? get successMessage => _successMessage;
//   String? get myEnquiriesError => _myEnquiriesError;

//   // ============================================
//   // ADMIN GETTERS
//   // ============================================

//   List<AdminBulkOrderEnquiryModel> get adminEnquiries =>
//       List.unmodifiable(_adminEnquiries);

//   bool get isLoadingAdminEnquiries =>
//       _isLoadingAdminEnquiries;

//   bool get isUpdatingBulkPrice => _isUpdatingBulkPrice;

//   bool get isUpdatingBulkNotes => _isUpdatingBulkNotes;

//   String? get adminEnquiriesError => _adminEnquiriesError;

//   String? get adminUpdateError => _adminUpdateError;

//   String? get adminUpdateSuccess => _adminUpdateSuccess;

//   // ============================================
//   // ENDPOINT 1: FETCH BULK PRODUCTS
//   // GET /products/
//   // ============================================

//   Future<void> fetchBulkProducts({
//     bool forceRefresh = false,
//   }) async {
//     if (_isLoading ||
//         (_products.isNotEmpty && !forceRefresh)) {
//       return;
//     }

//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();

//     try {
//       _products = await _service.fetchBulkProducts();
//     } catch (error) {
//       _errorMessage = _cleanError(error);
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // ENDPOINT 2: CUSTOMER ENQUIRIES
//   // GET /my-bulk-order-enquiries/
//   // ============================================

//   Future<void> fetchMyBulkEnquiries({
//     bool forceRefresh = false,
//   }) async {
//     if (_isLoadingMyEnquiries ||
//         (_myEnquiries.isNotEmpty && !forceRefresh)) {
//       return;
//     }

//     _isLoadingMyEnquiries = true;
//     _myEnquiriesError = null;
//     notifyListeners();

//     try {
//       _myEnquiries =
//           await _service.fetchMyBulkEnquiries();
//     } catch (error) {
//       _myEnquiriesError = _cleanError(error);
//     } finally {
//       _isLoadingMyEnquiries = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // ENDPOINT 3: SUBMIT BULK ENQUIRY
//   // POST /bulk-order-enquiry/
//   // ============================================

//   Future<bool> submitEnquiry({
//     required BulkOrderEnquiryModel enquiry,
//   }) async {
//     if (_isSubmitting) return false;

//     if (enquiry.products.isEmpty) {
//       _errorMessage = 'Select at least one bulk product.';
//       notifyListeners();
//       return false;
//     }

//     if (enquiry.products.any(
//       (product) => product.quantity <= 0,
//     )) {
//       _errorMessage =
//           'Product quantity must be greater than zero.';
//       notifyListeners();
//       return false;
//     }

//     _isSubmitting = true;
//     _errorMessage = null;
//     _successMessage = null;
//     notifyListeners();

//     try {
//       final result = await _service.submitEnquiry(
//         enquiry: enquiry,
//       );

//       _successMessage = result.message;

//       await fetchMyBulkEnquiries(forceRefresh: true);

//       return true;
//     } catch (error) {
//       _errorMessage = _cleanError(error);
//       return false;
//     } finally {
//       _isSubmitting = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // ENDPOINT 4: ADMIN FETCH ENQUIRIES
//   // GET /admin/bulk-order-enquiries/
//   // ============================================

//   Future<void> fetchAdminBulkEnquiries({
//     bool forceRefresh = false,
//   }) async {
//     if (_isLoadingAdminEnquiries ||
//         (_adminEnquiries.isNotEmpty && !forceRefresh)) {
//       return;
//     }

//     _isLoadingAdminEnquiries = true;
//     _adminEnquiriesError = null;
//     notifyListeners();

//     try {
//       _adminEnquiries =
//           await _service.fetchAdminBulkEnquiries();

//       // Newest enquiries first.
//       _adminEnquiries.sort((a, b) {
//         final aDate = a.createdAt;
//         final bDate = b.createdAt;

//         if (aDate == null && bDate == null) return 0;
//         if (aDate == null) return 1;
//         if (bDate == null) return -1;

//         return bDate.compareTo(aDate);
//       });
//     } catch (error) {
//       _adminEnquiriesError = _cleanError(error);
//     } finally {
//       _isLoadingAdminEnquiries = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // ENDPOINT 5: ADMIN UPDATE QUOTED PRICE
//   // PATCH /admin/bulk-order-enquiries/{id}/price/
//   // ============================================

//   Future<bool> updateAdminBulkOrderPrice({
//     required int enquiryId,
//     required double quotedPrice,
//   }) async {
//     if (_isUpdatingBulkPrice) return false;

//     _isUpdatingBulkPrice = true;
//     _adminUpdateError = null;
//     _adminUpdateSuccess = null;
//     notifyListeners();

//     try {
//       final message =
//           await _service.updateAdminBulkOrderPrice(
//         enquiryId: enquiryId,
//         quotedPrice: quotedPrice,
//       );

//       _adminUpdateSuccess = message;

//       // Fetch the latest enquiry data from the backend.
//       await fetchAdminBulkEnquiries(forceRefresh: true);

//       if (_adminEnquiriesError != null) {
//         _adminUpdateError =
//             'Price was saved, but refreshing the enquiry list failed: '
//             '$_adminEnquiriesError';
//         return false;
//       }

//       return true;
//     } catch (error) {
//       _adminUpdateError = _cleanError(error);
//       return false;
//     } finally {
//       _isUpdatingBulkPrice = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // ENDPOINT 6: ADMIN UPDATE NOTES
//   // PATCH /admin/bulk-order-enquiries/{id}/notes/
//   // ============================================

//   Future<bool> updateAdminBulkOrderNotes({
//     required int enquiryId,
//     required String adminNotes,
//   }) async {
//     if (_isUpdatingBulkNotes) return false;

//     _isUpdatingBulkNotes = true;
//     _adminUpdateError = null;
//     _adminUpdateSuccess = null;
//     notifyListeners();

//     try {
//       final message =
//           await _service.updateAdminBulkOrderNotes(
//         enquiryId: enquiryId,
//         adminNotes: adminNotes,
//       );

//       _adminUpdateSuccess = message;

//       // Fetch the latest enquiry data from the backend.
//       await fetchAdminBulkEnquiries(forceRefresh: true);

//       if (_adminEnquiriesError != null) {
//         _adminUpdateError =
//             'Notes were saved, but refreshing the enquiry list failed: '
//             '$_adminEnquiriesError';
//         return false;
//       }

//       return true;
//     } catch (error) {
//       _adminUpdateError = _cleanError(error);
//       return false;
//     } finally {
//       _isUpdatingBulkNotes = false;
//       notifyListeners();
//     }
//   }

//   // ============================================
//   // CLEAR MESSAGES
//   // ============================================

//   void clearMessages() {
//     _errorMessage = null;
//     _successMessage = null;
//     _adminUpdateError = null;
//     _adminUpdateSuccess = null;

//     notifyListeners();
//   }

//   void clearAdminUpdateMessages() {
//     _adminUpdateError = null;
//     _adminUpdateSuccess = null;

//     notifyListeners();
//   }

//   // ============================================
//   // ERROR HANDLING
//   // ============================================

//   String _cleanError(Object error) =>
//       error.toString().replaceFirst('Exception: ', '').trim();

//   @override
//   void dispose() {
//     _service.dispose();
//     super.dispose();
//   }
// }



import 'package:flutter/foundation.dart';

import '../models/bulk_order_model.dart';
import '../../services/bulk_order_service.dart';

class BulkOrderController extends ChangeNotifier {
  BulkOrderController._();

  static final BulkOrderController instance = BulkOrderController._();

  final BulkOrderService _service = BulkOrderService();

  // CUSTOMER-SIDE DATA
  List<BulkOrderProductModel> _products = [];
  List<MyBulkOrderEnquiryModel> _myEnquiries = [];

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isLoadingMyEnquiries = false;

  String? _errorMessage;
  String? _successMessage;
  String? _myEnquiriesError;

  // ADMIN-SIDE DATA
  List<AdminBulkOrderEnquiryModel> _adminEnquiries = [];

  bool _isLoadingAdminEnquiries = false;
  bool _isUpdatingBulkPrice = false;
  bool _isUpdatingBulkNotes = false;

  String? _adminEnquiriesError;
  String? _adminUpdateError;
  String? _adminUpdateSuccess;

  // CUSTOMER GETTERS
  List<BulkOrderProductModel> get products => List.unmodifiable(_products);
  List<MyBulkOrderEnquiryModel> get myEnquiries =>
      List.unmodifiable(_myEnquiries);

  bool get isLoading => _isLoading;
  bool get isLoadingProducts => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get isLoadingMyEnquiries => _isLoadingMyEnquiries;

  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get myEnquiriesError => _myEnquiriesError;

  // ADMIN GETTERS
  List<AdminBulkOrderEnquiryModel> get adminEnquiries =>
      List.unmodifiable(_adminEnquiries);

  bool get isLoadingAdminEnquiries => _isLoadingAdminEnquiries;
  bool get isUpdatingBulkPrice => _isUpdatingBulkPrice;
  bool get isUpdatingBulkNotes => _isUpdatingBulkNotes;

  String? get adminEnquiriesError => _adminEnquiriesError;
  String? get adminUpdateError => _adminUpdateError;
  String? get adminUpdateSuccess => _adminUpdateSuccess;

  // ENDPOINT 1: FETCH BULK PRODUCTS
  Future<void> fetchBulkProducts({bool forceRefresh = false}) async {
    if (_isLoading || (_products.isNotEmpty && !forceRefresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _service.fetchBulkProducts();
    } catch (error) {
      _errorMessage = _cleanError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ENDPOINT 2: CUSTOMER ENQUIRIES
  Future<void> fetchMyBulkEnquiries({bool forceRefresh = false}) async {
    if (_isLoadingMyEnquiries ||
        (_myEnquiries.isNotEmpty && !forceRefresh)) {
      return;
    }

    _isLoadingMyEnquiries = true;
    _myEnquiriesError = null;
    notifyListeners();

    try {
      _myEnquiries = await _service.fetchMyBulkEnquiries();
    } catch (error) {
      _myEnquiriesError = _cleanError(error);
    } finally {
      _isLoadingMyEnquiries = false;
      notifyListeners();
    }
  }

  // ENDPOINT 3: SUBMIT BULK ENQUIRY
  Future<bool> submitEnquiry({
    required BulkOrderEnquiryModel enquiry,
    required bool isGuest,
  }) async {
    if (_isSubmitting) return false;

    if (enquiry.products.isEmpty) {
      _errorMessage = 'Select at least one bulk product.';
      notifyListeners();
      return false;
    }

    if (enquiry.products.any((product) => product.quantity <= 0)) {
      _errorMessage = 'Product quantity must be greater than zero.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final result = await _service.submitEnquiry(
        enquiry: enquiry,
        isGuest: isGuest,
      );

      _successMessage = result.message;

      // Guest enquiries are not part of the authenticated customer's list.
      if (!isGuest) {
        await fetchMyBulkEnquiries(forceRefresh: true);
      }

      return true;
    } catch (error) {
      _errorMessage = _cleanError(error);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ENDPOINT 4: ADMIN FETCH ENQUIRIES
  Future<void> fetchAdminBulkEnquiries({bool forceRefresh = false}) async {
    if (_isLoadingAdminEnquiries ||
        (_adminEnquiries.isNotEmpty && !forceRefresh)) {
      return;
    }

    _isLoadingAdminEnquiries = true;
    _adminEnquiriesError = null;
    notifyListeners();

    try {
      _adminEnquiries = await _service.fetchAdminBulkEnquiries();
      _adminEnquiries.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    } catch (error) {
      _adminEnquiriesError = _cleanError(error);
    } finally {
      _isLoadingAdminEnquiries = false;
      notifyListeners();
    }
  }

  // ENDPOINT 5: ADMIN UPDATE QUOTED PRICE
  Future<bool> updateAdminBulkOrderPrice({
    required int enquiryId,
    required double quotedPrice,
  }) async {
    if (_isUpdatingBulkPrice) return false;

    _isUpdatingBulkPrice = true;
    _adminUpdateError = null;
    _adminUpdateSuccess = null;
    notifyListeners();

    try {
      final message = await _service.updateAdminBulkOrderPrice(
        enquiryId: enquiryId,
        quotedPrice: quotedPrice,
      );
      _adminUpdateSuccess = message;
      await fetchAdminBulkEnquiries(forceRefresh: true);

      if (_adminEnquiriesError != null) {
        _adminUpdateError =
            'Price was saved, but refreshing the enquiry list failed: '
            '$_adminEnquiriesError';
        return false;
      }
      return true;
    } catch (error) {
      _adminUpdateError = _cleanError(error);
      return false;
    } finally {
      _isUpdatingBulkPrice = false;
      notifyListeners();
    }
  }

  // ENDPOINT 6: ADMIN UPDATE NOTES
  Future<bool> updateAdminBulkOrderNotes({
    required int enquiryId,
    required String adminNotes,
  }) async {
    if (_isUpdatingBulkNotes) return false;

    _isUpdatingBulkNotes = true;
    _adminUpdateError = null;
    _adminUpdateSuccess = null;
    notifyListeners();

    try {
      final message = await _service.updateAdminBulkOrderNotes(
        enquiryId: enquiryId,
        adminNotes: adminNotes,
      );
      _adminUpdateSuccess = message;
      await fetchAdminBulkEnquiries(forceRefresh: true);

      if (_adminEnquiriesError != null) {
        _adminUpdateError =
            'Notes were saved, but refreshing the enquiry list failed: '
            '$_adminEnquiriesError';
        return false;
      }
      return true;
    } catch (error) {
      _adminUpdateError = _cleanError(error);
      return false;
    } finally {
      _isUpdatingBulkNotes = false;
      notifyListeners();
    }
  }

  // CLEAR MESSAGES
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _adminUpdateError = null;
    _adminUpdateSuccess = null;
    notifyListeners();
  }

  void clearAdminUpdateMessages() {
    _adminUpdateError = null;
    _adminUpdateSuccess = null;
    notifyListeners();
  }

  // ERROR HANDLING
  String _cleanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '').trim();

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
