
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import '../../core/storage/localstorageconstants.dart';
import '../models/customer_profile_model.dart';
import '/services/customer_profile_service.dart';
import '../../data/controllers/login_controller.dart';

class CustomerProfileController extends ChangeNotifier {
  CustomerProfileController._();

  static final CustomerProfileController instance =
      CustomerProfileController._();

  final CustomerProfileService _service =
      CustomerProfileService.instance;

  CustomerProfileModel? profile;

  bool isLoading = false;
  bool isUpdating = false;
  bool isUploadingImage = false;

  String? errorMessage;
  String? successMessage;

  // GET LOGIN ACCESS TOKEN
  Future<String?> get _accessToken =>
    LocalStorage.getAccessToken();

  // CHECK PROFILE DATA
  bool get hasProfile => profile != null;

  // FETCH CUSTOMER PROFILE
  Future<bool> fetchProfile() async {
    final token = await _accessToken;

    if (token == null || token.isEmpty) {
      errorMessage = 'Please login to view your profile.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      profile = await _service.getProfile(
        accessToken: token,
      );

      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // UPDATE CUSTOMER PROFILE
 
Future<bool> updateProfile({
  String? firstName,
  String? lastName,
  String? mobile,
  String? gender,
  String? dateOfBirth,
}) async {
  final token =await _accessToken;

  if (token == null || token.isEmpty) {
    errorMessage = 'Please login to update your profile.';
    notifyListeners();
    return false;
  }

  isUpdating = true;
  errorMessage = null;
  successMessage = null;
  notifyListeners();

  try {
    profile = await _service.updateProfile(
      accessToken: token,
      firstName: firstName,
      lastName: lastName,
      mobile: mobile,
      gender: gender,
      dateOfBirth: dateOfBirth,
    );

    successMessage = 'Profile updated successfully.';
    return true;
  } catch (e) {
    errorMessage = _cleanError(e);
    return false;
  } finally {
    isUpdating = false;
    notifyListeners();
  }
}


  // UPLOAD PROFILE PICTURE
  Future<bool> uploadProfilePicture({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final token =await _accessToken;

    if (token == null || token.isEmpty) {
      errorMessage = 'Please login to upload your profile picture.';
      notifyListeners();
      return false;
    }

    isUploadingImage = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      profile = await _service.uploadProfilePicture(
        accessToken: token,
        imageBytes: imageBytes,
        fileName: fileName,
      );

      successMessage = 'Profile picture updated successfully.';
      return true;
    } catch (e) {
      errorMessage = _cleanError(e);
      return false;
    } finally {
      isUploadingImage = false;
      notifyListeners();
    }
  }

  // CLEAR MESSAGES
  void clearMessages() {
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  // CLEAN ERROR MESSAGE
  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
