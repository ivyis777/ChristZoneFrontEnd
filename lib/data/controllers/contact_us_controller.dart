import 'package:flutter/material.dart';

import '../models/contact_us_model.dart';
import '/services/contact_us_service.dart';

class ContactUsController extends ChangeNotifier {
  ContactUsController._();

  static final ContactUsController instance =
      ContactUsController._();

  final ContactUsService _service = ContactUsService.instance;

  bool _isSubmitting = false;
  String? _successMessage;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;

  String? get successMessage => _successMessage;

  String? get errorMessage => _errorMessage;

  Future<bool> submitContactUs({
    required String fullName,
    required String phoneNumber,
    required String emailAddress,
    required String subject,
    required String message,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _successMessage = null;
    _errorMessage = null;

    notifyListeners();

    try {
      final request = ContactUsRequest(
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        emailAddress: emailAddress.trim(),
        subject: subject.trim(),
        message: message.trim(),
      );

      final response = await _service.submitContactUs(request);

      _successMessage = response.message;

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _successMessage = null;
    _errorMessage = null;

    notifyListeners();
  }
}