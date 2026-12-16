
// import 'package:flutter/foundation.dart';

// import '../models/customization_enquiry_model.dart';
// import '/services/customization_enquiry_service.dart';

// class CustomizationEnquiryController extends ChangeNotifier {
//   CustomizationEnquiryController._();

//   static final CustomizationEnquiryController instance =
//       CustomizationEnquiryController._();

//   final CustomizationEnquiryService _service =
//       CustomizationEnquiryService.instance;

//   bool isSubmitting = false;
//   bool isFetching = false;

//   String? errorMessage;
//   String? fetchErrorMessage;
//   String? successMessage;

//   CustomizationEnquiryResponse? lastResponse;

//   List<CustomerCustomizationEnquiry> myEnquiries = [];

//   Future<bool> submit(CustomizationEnquiryModel enquiry) async {
//     if (isSubmitting) return false;

//     isSubmitting = true;
//     errorMessage = null;
//     successMessage = null;
//     notifyListeners();

//     try {
//       final response = await _service.submitEnquiry(enquiry);

//       lastResponse = response;

//       if (response.success) {
//         successMessage = response.message;
//         await fetchMyEnquiries(forceRefresh: true);
//         return true;
//       } else {
//         errorMessage = response.message;
//         return false;
//       }
//     } catch (e) {
//       errorMessage = e.toString().replaceFirst('Exception: ', '');
//       return false;
//     } finally {
//       isSubmitting = false;
//       notifyListeners();
//     }
//   }

//   Future<void> fetchMyEnquiries({
//     bool forceRefresh = false,
//   }) async {
//     if (isFetching) return;

//     isFetching = true;
//     fetchErrorMessage = null;
//     notifyListeners();

//     try {
//       final enquiries = await _service.fetchMyEnquiries();
//       myEnquiries = enquiries;
//     } catch (e) {
//       fetchErrorMessage =
//           e.toString().replaceFirst('Exception: ', '');
//     } finally {
//       isFetching = false;
//       notifyListeners();
//     }
//   }
// }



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
  bool isFetching = false;

  String? errorMessage;
  String? fetchErrorMessage;
  String? successMessage;

  CustomizationEnquiryResponse? lastResponse;

  List<CustomerCustomizationEnquiry> myEnquiries = [];

  Future<bool> submit(
    CustomizationEnquiryModel enquiry, {
    bool isGuest = false,
  }) async {
    if (isSubmitting) return false;

    isSubmitting = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      final response = await _service.submitEnquiry(
        enquiry,
        isGuest: isGuest,
      );

      lastResponse = response;

      if (response.success) {
        successMessage = response.message;

        // Guest enquiries are not part of the logged-in user's enquiry list.
        if (!isGuest) {
          await fetchMyEnquiries(forceRefresh: true);
        }

        return true;
      } else {
        errorMessage = response.message;
        return false;
      }
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyEnquiries({
    bool forceRefresh = false,
  }) async {
    if (isFetching) return;

    isFetching = true;
    fetchErrorMessage = null;
    notifyListeners();

    try {
      final enquiries = await _service.fetchMyEnquiries();
      myEnquiries = enquiries;
    } catch (e) {
      fetchErrorMessage =
          e.toString().replaceFirst('Exception: ', '');
    } finally {
      isFetching = false;
      notifyListeners();
    }
  }
}
