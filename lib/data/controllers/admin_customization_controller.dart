import 'package:flutter/foundation.dart';

import '../models/admin_customization_model.dart';
import '/services/admin_customization_service.dart';

class AdminCustomizationController extends ChangeNotifier {
  AdminCustomizationController._();

  static final AdminCustomizationController instance =AdminCustomizationController._();

  final AdminCustomizationService _service = AdminCustomizationService();

  List<AdminCustomizationEnquiryModel> _enquiries = [];
  bool _isLoading = false;
  bool _isUpdatingQuotation = false;
  int? _updatingEnquiryId;
  String? _errorMessage;
  String? _successMessage;

  List<AdminCustomizationEnquiryModel> get enquiries =>
      List.unmodifiable(_enquiries);

  bool get isLoading => _isLoading;
  bool get isUpdatingQuotation => _isUpdatingQuotation;
  int? get updatingEnquiryId => _updatingEnquiryId;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> fetchEnquiries({bool forceRefresh = false}) async {
    if (_isLoading) return false;
    if (_enquiries.isNotEmpty && !forceRefresh) return true;

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await _service.fetchEnquiries();
      _enquiries = response
          .map(AdminCustomizationEnquiryModel.fromJson)
          .toList();

      _enquiries.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });

      return true;
    } catch (error) {
      _errorMessage = _cleanError(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateQuotationPrice({
    required int enquiryId,
    required String quotedPrice,
    required String adminNotes,
  }) async {
    if (_isUpdatingQuotation) return false;

    _isUpdatingQuotation = true;
    _updatingEnquiryId = enquiryId;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await _service.updateQuotationPrice(
        enquiryId: enquiryId,
        quotedPrice: quotedPrice,
        adminNotes: adminNotes,
      );

      final savedPrice =
          (response['quoted_price'] ?? quotedPrice).toString().trim();
      final savedNotes =
          (response['admin_notes'] ?? adminNotes).toString().trim();

      final index =
          _enquiries.indexWhere((item) => item.enquiryId == enquiryId);

      if (index != -1) {
        final old = _enquiries[index];
        _enquiries[index] = AdminCustomizationEnquiryModel(
          enquiryId: old.enquiryId,
          userId: old.userId,
          username: old.username,
          customerName: old.customerName,
          productId: old.productId,
          productName: old.productName,
          productImage: old.productImage,
          phone: old.phone,
          email: old.email,
          comment: old.comment,
          status: old.status,
          createdAt: old.createdAt,
          quotedPrice: savedPrice,
          adminNotes: savedNotes,
          orderId: old.orderId,
          paymentStatus: old.paymentStatus,
          razorpayOrderId: old.razorpayOrderId,
          razorpayPaymentId: old.razorpayPaymentId,
          paymentAmount: old.paymentAmount,
          paidAt: old.paidAt,
        );
      }

      _successMessage = response['message']?.toString() ??
          'Quotation and admin notes saved successfully.';
      return true;
    } catch (error) {
      _errorMessage = _cleanError(error);
      return false;
    } finally {
      _isUpdatingQuotation = false;
      _updatingEnquiryId = null;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _cleanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '').trim();
}
