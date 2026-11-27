import 'package:flutter/foundation.dart';

import '../models/customization_enquiry_model.dart';
import '/services/customization_enquiry_service.dart';

class CustomizationEnquiryController extends ChangeNotifier {
  CustomizationEnquiryController._();

  static final CustomizationEnquiryController instance =
      CustomizationEnquiryController._();

  final CustomizationEnquiryService _service =
      CustomizationEnquiryService.instance;

  bool isSubmitting = false;
  String? errorMessage;
  String? successMessage;
  CustomizationEnquiryResponse? lastResponse;

  bool isFetching = false;
  String? fetchErrorMessage;
  List<CustomerCustomizationEnquiry> myEnquiries = [];

  Future<bool> submit(CustomizationEnquiryModel enquiry) async {
    if (isSubmitting) return false;

    isSubmitting = true;
    errorMessage = null;
    successMessage = null;
    lastResponse = null;
    notifyListeners();

    try {
      final response = await _service.submitEnquiry(enquiry);
      lastResponse = response;

      if (!response.success) {
        errorMessage = response.message;
        return false;
      }

      successMessage = response.message;

      // Fetch again after submission so the latest saved enquiry is available
      // when My Orders is opened. This requires the backend POST to save it.
      await fetchMyEnquiries(forceRefresh: true);

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Customization Enquiry Controller Error: $e');
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyEnquiries({bool forceRefresh = false}) async {
    // Avoid duplicate simultaneous requests. A later page refresh can retry.
    if (isFetching) return;

    isFetching = true;
    fetchErrorMessage = null;
    notifyListeners();

    try {
      // Always request the latest server data. Do not return early just
      // because an older list is already cached in memory.
      final enquiries = await _service.fetchMyEnquiries();
      myEnquiries = enquiries;

      debugPrint(
        'Fetched ${myEnquiries.length} customization enquiries successfully.',
      );

      for (final enquiry in myEnquiries) {
        debugPrint(
          'Enquiry ID: ${enquiry.enquiryId}, '
          'Product ID: ${enquiry.productId}, '
          'Product: ${enquiry.productName}',
        );
      }
    } catch (e) {
      fetchErrorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Fetch Customization Enquiries Error: $e');
    } finally {
      isFetching = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    errorMessage = null;
    successMessage = null;
    lastResponse = null;
    fetchErrorMessage = null;
    notifyListeners();
  }

  void clearEnquiries() {
    myEnquiries = [];
    fetchErrorMessage = null;
    notifyListeners();
  }
}
