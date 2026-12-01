import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/storage/localstorageconstants.dart';
import '/services/login_service.dart';

class LoginController extends ChangeNotifier {
  LoginController._();

  static final LoginController instance = LoginController._();

  final LoginService _service = LoginService.instance;

  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  String? accessToken;
  String? refreshToken;
  Map<String, dynamic>? user;
  String? get currentUserId {
    final id = user?['id'] ?? user?['user_id'] ?? user?['pk'];
    final value = id?.toString();

    if (value == null || value.isEmpty || value == 'null') {
      return null;
    }

    return value;
  }

  Map<String, List<String>> registrationFieldErrors = {};

  bool get isLoggedIn =>
      accessToken != null && accessToken!.isNotEmpty;

  Future<void> restoreSession() async {
    try {
      accessToken = await LocalStorage.getAccessToken();
      refreshToken = await LocalStorage.getRefreshToken();

      if (accessToken != null && accessToken!.isNotEmpty) {
        final jwtClaims = _decodeJwtPayload(accessToken!);
        user = {...jwtClaims};
      } else {
        accessToken = null;
        refreshToken = null;
        user = null;
      }
    } catch (e) {
      debugPrint('Restore session error: $e');
      accessToken = null;
      refreshToken = null;
      user = null;
    }

    notifyListeners();
  }

  bool _asBool(dynamic value) {
    return value == true ||
        value?.toString().toLowerCase() == 'true' ||
        value?.toString() == '1';
  }

  bool get isAdmin {
    if (user == null) return false;

    final role = user!['role']?.toString().toLowerCase();
    final roles = user!['roles'];

    final hasAdminRole = role == 'admin' ||
        role == 'administrator' ||
        (roles is List &&
            roles.any(
              (item) =>
                  item.toString().toLowerCase() == 'admin' ||
                  item.toString().toLowerCase() == 'administrator',
            ));

    return _asBool(user!['is_admin']) ||
        _asBool(user!['is_staff']) ||
        _asBool(user!['is_superuser']) ||
        hasAdminRole;
  }

  /// Decode JWT payload to read role/permission claims.
  /// This does NOT verify the JWT signature.
  Map<String, dynamic> _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};

      final normalizedPayload = base64Url.normalize(parts[1]);
      final decodedPayload =
          utf8.decode(base64Url.decode(normalizedPayload));
      final payload = jsonDecode(decodedPayload);

      if (payload is Map<String, dynamic>) return payload;
      if (payload is Map) return Map<String, dynamic>.from(payload);
      return {};
    } catch (e) {
      debugPrint('JWT payload decode failed: $e');
      return {};
    }
  }

  /// LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;

    accessToken = null;
    refreshToken = null;
    user = null;

    notifyListeners();

    try {
      final response = await _service.login(
        email: email,
        password: password,
      );

      // Supports the token keys used by common backend responses.
      final tokenData = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : response;

      final access = (tokenData['access'] ?? tokenData['access_token'])
          ?.toString();
      final refresh = (tokenData['refresh'] ?? tokenData['refresh_token'])
          ?.toString();

      if (access == null || access.isEmpty) {
        throw Exception('Access token was not received.');
      }

      if (refresh == null || refresh.isEmpty) {
        throw Exception('Refresh token was not received.');
      }

      // Persist both tokens securely for use by all API services.
      await LocalStorage.saveTokens(
        accessToken: access,
        refreshToken: refresh,
      );

      accessToken = access;
      refreshToken = refresh;

      final jwtClaims = _decodeJwtPayload(accessToken!);

      final Map<String, dynamic> responseUser =
          tokenData['user'] is Map
              ? Map<String, dynamic>.from(tokenData['user'])
              : {};

      user = {
        ...jwtClaims,
        ...tokenData,
        ...responseUser,
      };

      successMessage =
          response['message']?.toString() ?? 'Login successful.';

      debugPrint('========== LOGIN DEBUG ==========');
      debugPrint('Username: ${user?['username']}');
      debugPrint('Role: ${user?['role']}');
      debugPrint('Logged-in user data: $user');
      debugPrint('Logged-in user ID: $currentUserId');
      debugPrint('Final isAdmin: $isAdmin');
      debugPrint('Access and refresh tokens saved securely.');
      debugPrint('=================================');

      return true;
    } catch (e) {
      accessToken = null;
      refreshToken = null;
      user = null;

      errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Login Controller Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// REGISTER
  Future<bool> register({
    required String username,
    String? firstName,
    String? lastName,
    required String email,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    registrationFieldErrors = {};

    notifyListeners();

    try {
      final response = await _service.register(
        username: username,
        firstName: firstName,
        lastName: lastName,
        email: email,
        mobile: mobile,
        password: password,
        confirmPassword: confirmPassword,
      );

      successMessage =
          response['message']?.toString() ??
          'OTP sent to your email. Please verify your account.';
      return true;
    } on RegistrationValidationException catch (e) {
      registrationFieldErrors = e.fieldErrors;

      final emailErrors = e.fieldErrors.entries
          .where((entry) => entry.key.toLowerCase() == 'email')
          .expand((entry) => entry.value)
          .toList();

      final isDuplicateEmail = emailErrors.any((message) {
        final error = message.toLowerCase();
        return error.contains('already registered') ||
            error.contains('already exists');
      });

      if (!isDuplicateEmail) {
        errorMessage = null;
        debugPrint('Registration Field Errors: $registrationFieldErrors');
        return false;
      }

      try {
        final response = await _service.resendOtp(email: email.trim());
        registrationFieldErrors = {};
        successMessage =
            response['message']?.toString() ??
            'OTP sent successfully. Please verify your email.';
        return true;
      } catch (resendError) {
        final message = resendError
            .toString()
            .replaceFirst('Exception: ', '');
        final lowerMessage = message.toLowerCase();

        final isRateLimited =
            lowerMessage.contains('wait') &&
            lowerMessage.contains('60');

        if (isRateLimited) {
          registrationFieldErrors = {};
          successMessage =
              'An OTP was recently sent. Please use it or wait before requesting another.';
          return true;
        }

        errorMessage = message;
        debugPrint('Resend OTP Recovery Error: $resendError');
        return false;
      }
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Registration Controller Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// VERIFY EMAIL OTP
  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      final response = await _service.verifyOtp(email: email, otp: otp);
      successMessage =
          response['message']?.toString() ??
          'Email verified successfully. You can now log in.';
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('OTP Verification Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// RESEND EMAIL OTP
  Future<bool> resendOtp({required String email}) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      final response = await _service.resendOtp(email: email);
      successMessage =
          response['message']?.toString() ?? 'New OTP sent successfully.';
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Resend OTP Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // PASSWORD RESET
  // These methods are separate from registration email OTP.
  // --------------------------------------------------

  bool isPasswordResetLoading = false;
  String? passwordResetErrorMessage;
  String? passwordResetSuccessMessage;

  /// Requests a password-reset OTP using the registered email.
  /// Backend intentionally returns a generic message for privacy.
  Future<bool> forgotPassword({required String email}) async {
    isPasswordResetLoading = true;
    passwordResetErrorMessage = null;
    passwordResetSuccessMessage = null;
    notifyListeners();

    try {
      final response = await _service.forgotPassword(email: email.trim());
      passwordResetSuccessMessage =
          response['message']?.toString() ??
          'If the account exists, a password reset OTP will be sent.';
      return true;
    } catch (e) {
      passwordResetErrorMessage =
          e.toString().replaceFirst('Exception: ', '');
      debugPrint('Forgot Password Controller Error: $e');
      return false;
    } finally {
      isPasswordResetLoading = false;
      notifyListeners();
    }
  }

  /// Verifies the reset OTP and changes the password in one API request.
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    isPasswordResetLoading = true;
    passwordResetErrorMessage = null;
    passwordResetSuccessMessage = null;
    notifyListeners();

    try {
      final response = await _service.resetPassword(
        email: email.trim(),
        otp: otp.trim(),
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      passwordResetSuccessMessage =
          response['message']?.toString() ??
          'Password reset successfully. Please log in.';
      return true;
    } catch (e) {
      passwordResetErrorMessage =
          e.toString().replaceFirst('Exception: ', '');
      debugPrint('Reset Password Controller Error: $e');
      return false;
    } finally {
      isPasswordResetLoading = false;
      notifyListeners();
    }
  }

  void clearPasswordResetMessages() {
    passwordResetErrorMessage = null;
    passwordResetSuccessMessage = null;
    notifyListeners();
  }

  /// LOGOUT
  Future<void> logout() async {
    accessToken = null;
    refreshToken = null;
    user = null;
    errorMessage = null;
    successMessage = null;
    registrationFieldErrors = {};

    await LocalStorage.clearTokens();
    notifyListeners();
  }

  void clearMessages() {
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  void clearRegistrationFieldErrors() {
    registrationFieldErrors.clear();
    notifyListeners();
  }
}
