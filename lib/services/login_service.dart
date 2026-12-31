// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../../core/constants/app_url.dart';
// import '../../core/storage/localstorageconstants.dart';

// class RegistrationValidationException implements Exception {
//   RegistrationValidationException(this.fieldErrors);

//   final Map<String, List<String>> fieldErrors;

//   @override
//   String toString() => fieldErrors.entries
//       .map((entry) => '${entry.key}: ${entry.value.join(', ')}')
//       .join('\n');
// }

// class LoginService {
//   LoginService._() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final LoginService instance = LoginService._();

//   late final http.Client _client;

//   Future<Map<String, dynamic>> login({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       final response = await _client.post(
//         Uri.parse(AppUrl.login),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email.trim(),
//           'password': password,
//         }),
//       );

//       debugPrint('Login Status: ${response.statusCode}');
//       debugPrint('Login Response: ${response.body}');

//       final decoded = jsonDecode(response.body);
//       if (response.statusCode == 200) {
//         final result = Map<String, dynamic>.from(decoded);

//         // Supports tokens returned at the top level or inside "data".
//         final tokenData = result['data'] is Map
//             ? Map<String, dynamic>.from(result['data'] as Map)
//             : result;

//         final accessToken =
//             (tokenData['access_token'] ?? tokenData['access'])?.toString();
//         final refreshToken =
//             (tokenData['refresh_token'] ?? tokenData['refresh'])?.toString();

//         if (accessToken != null &&
//             accessToken.isNotEmpty &&
//             refreshToken != null &&
//             refreshToken.isNotEmpty) {
//           await LocalStorage.saveTokens(
//             accessToken: accessToken,
//             refreshToken: refreshToken,
//           );
//           debugPrint('Login tokens saved securely.');
//         } else {
//           debugPrint(
//             'Login succeeded, but access/refresh token fields were not '
//             'found. Check the login API response structure.',
//           );
//         }

//         return result;
//       }
//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Login API Error: $e');
//       rethrow;
//     }
//   }

//   Future<Map<String, dynamic>> register({
//     required String username,
//     String? firstName,
//     String? lastName,
//     required String email,
//     required String mobile,
//     required String password,
//     required String confirmPassword,
//   }) async {
//     try {
//       final Map<String, dynamic> body = {
//         'username': username.trim(),
//         'email': email.trim(),
//         'mobile': mobile.trim(),
//         'password': password,
//         'confirm_password': confirmPassword,
//       };

//       if (firstName != null && firstName.trim().isNotEmpty) {
//         body['first_name'] = firstName.trim();
//       }
//       if (lastName != null && lastName.trim().isNotEmpty) {
//         body['last_name'] = lastName.trim();
//       }

//       final response = await _client.post(
//         Uri.parse(AppUrl.register),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(body),
//       );

//       debugPrint('Register Status: ${response.statusCode}');
//       debugPrint('Register Response: ${response.body}');

//       final dynamic decoded;
//       try {
//         decoded = jsonDecode(response.body);
//       } on FormatException {
//         throw Exception(
//           'Server returned an invalid registration response '
//           '(HTTP ${response.statusCode}).',
//         );
//       }

//       // Preserve the current success and 503 OTP-delivery handling.
//       if ((response.statusCode == 200 ||
//               response.statusCode == 201) &&
//           decoded is Map) {
//         return Map<String, dynamic>.from(decoded);
//       }

//       final fieldErrors = _extractFieldErrors(decoded);
//       if (fieldErrors.isNotEmpty) {
//         throw RegistrationValidationException(fieldErrors);
//       }

//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Register API Error: $e');
//       rethrow;
//     }
//   }
//   Future<Map<String, dynamic>> forgotPassword({
//     required String email,
//   }) async {
//     try {
//       final response = await _client.post(
//         Uri.parse(AppUrl.forgotPassword),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email.trim(),
//         }),
//       );

//       debugPrint('Forgot Password Status: ${response.statusCode}');
//       debugPrint('Forgot Password Response: ${response.body}');

//       final decoded = _decodeResponse(response);
//       if (response.statusCode == 200 && decoded is Map) {
//         return Map<String, dynamic>.from(decoded);
//       }

//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Forgot Password API Error: $e');
//       rethrow;
//     }
//   }
//   Future<Map<String, dynamic>> resetPassword({
//     required String email,
//     required String otp,
//     required String newPassword,
//     required String confirmPassword,
//   }) async {
//     try {
//       final response = await _client.post(
//         Uri.parse(AppUrl.resetPassword),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email.trim(),
//           'otp': otp.trim(),
//           'new_password': newPassword,
//           'confirm_password': confirmPassword,
//         }),
//       );

//       debugPrint('Reset Password Status: ${response.statusCode}');
//       debugPrint('Reset Password Response: ${response.body}');

//       final decoded = _decodeResponse(response);
//       if (response.statusCode == 200 && decoded is Map) {
//         return Map<String, dynamic>.from(decoded);
//       }

//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Reset Password API Error: $e');
//       rethrow;
//     }
//   }

//   dynamic _decodeResponse(http.Response response) {
//     try {
//       return jsonDecode(response.body);
//     } on FormatException {
//       throw Exception(
//         'Server returned an invalid response (HTTP ${response.statusCode}).',
//       );
//     }
//   }

//   Map<String, List<String>> _extractFieldErrors(dynamic decoded) {
//     if (decoded is! Map) return {};

//     final rawErrors =
//         decoded['errors'] is Map ? decoded['errors'] : decoded;
//     if (rawErrors is! Map) return {};

//     const metadataKeys = {
//       'success',
//       'message',
//       'detail',
//       'error',
//       'errors',
//     };

//     final result = <String, List<String>>{};
//     for (final entry in rawErrors.entries) {
//       final key = entry.key.toString().trim().toLowerCase();
//       if (metadataKeys.contains(key)) continue;

//       final messages = _flattenErrorMessages(entry.value);
//       if (messages.isNotEmpty) {
//         result[key] = [...?result[key], ...messages];
//       }
//     }
//     return result;
//   }

//   List<String> _flattenErrorMessages(dynamic value) {
//     if (value == null) return [];
//     if (value is List) {
//       return value.expand(_flattenErrorMessages).toList();
//     }
//     if (value is Map) {
//       final messages = <String>[];
//       value.forEach((key, nestedValue) {
//         final nested = _flattenErrorMessages(nestedValue);
//         if (nested.isNotEmpty) {
//           messages.addAll(nested);
//         } else {
//           messages.add('$key: $nestedValue');
//         }
//       });
//       return messages;
//     }
//     final message = value.toString().trim();
//     return message.isEmpty ? [] : [message];
//   }

//   Future<Map<String, dynamic>> verifyOtp({
//     required String email,
//     required String otp,
//   }) async {
//     try {
//       final response = await _client.post(
//         Uri.parse(AppUrl.verifyOtp),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email.trim(),
//           'otp': otp.trim(),
//         }),
//       );

//       debugPrint('Verify OTP Status: ${response.statusCode}');
//       debugPrint('Verify OTP Response: ${response.body}');

//       final decoded = jsonDecode(response.body);
//       if (response.statusCode == 200) {
//         return Map<String, dynamic>.from(decoded);
//       }
//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Verify OTP API Error: $e');
//       rethrow;
//     }
//   }

//   Future<Map<String, dynamic>> resendOtp({
//     required String email,
//   }) async {
//     try {
//       final response = await _client.post(
//         Uri.parse(AppUrl.resendOtp),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email.trim(),
//         }),
//       );

//       debugPrint('Resend OTP Status: ${response.statusCode}');
//       debugPrint('Resend OTP Response: ${response.body}');

//       final decoded = jsonDecode(response.body);
//       if (response.statusCode == 200) {
//         return Map<String, dynamic>.from(decoded);
//       }
//       throw Exception(_getErrorMessage(decoded));
//     } catch (e) {
//       debugPrint('Resend OTP API Error: $e');
//       rethrow;
//     }
//   }

//   String _getErrorMessage(dynamic response) {
//     if (response is Map) {
//       return response['error']?.toString() ??
//           response['message']?.toString() ??
//           response['detail']?.toString() ??
//           response['errors']?.toString() ??
//           'Something went wrong. Please try again.';
//     }
//     return 'Something went wrong. Please try again.';
//   }

//   void dispose() {
//     _client.close();
//   }
// }



import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cart_http_client.dart';
import '../../core/constants/app_url.dart';
import '../../core/storage/localstorageconstants.dart';

class RegistrationValidationException implements Exception {
  RegistrationValidationException(this.fieldErrors);

  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => fieldErrors.entries
      .map((entry) => '${entry.key}: ${entry.value.join(', ')}')
      .join('\n');
}

class LoginService {
  LoginService._() {
    _client = createCartHttpClient();
  }

  static final LoginService instance = LoginService._();

  late final http.Client _client;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(AppUrl.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      debugPrint('Login Status: ${response.statusCode}');
      debugPrint('Login Response: ${response.body}');

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final result = Map<String, dynamic>.from(decoded);

        final tokenData = result['data'] is Map
            ? Map<String, dynamic>.from(result['data'] as Map)
            : result;

        final accessToken =
            (tokenData['access_token'] ?? tokenData['access'])?.toString();
        final refreshToken =
            (tokenData['refresh_token'] ?? tokenData['refresh'])?.toString();

        if (accessToken != null &&
            accessToken.isNotEmpty &&
            refreshToken != null &&
            refreshToken.isNotEmpty) {
          await LocalStorage.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );
          debugPrint('Login tokens saved securely.');
        } else {
          debugPrint(
            'Login succeeded, but access/refresh token fields were not '
            'found. Check the login API response structure.',
          );
        }

        return result;
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Login API Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    String? firstName,
    String? lastName,
    required String email,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'username': username.trim(),
        'email': email.trim(),
        'mobile': mobile.trim(),
        'password': password,
        'confirm_password': confirmPassword,
      };

      if (firstName != null && firstName.trim().isNotEmpty) {
        body['first_name'] = firstName.trim();
      }
      if (lastName != null && lastName.trim().isNotEmpty) {
        body['last_name'] = lastName.trim();
      }

      final response = await _client.post(
        Uri.parse(AppUrl.register),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('Register Status: ${response.statusCode}');
      debugPrint('Register Response: ${response.body}');

      final dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Server returned an invalid registration response '
          '(HTTP ${response.statusCode}).',
        );
      }

      if ((response.statusCode == 200 ||
              response.statusCode == 201) &&
          decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      final fieldErrors = _extractFieldErrors(decoded);
      if (fieldErrors.isNotEmpty) {
        throw RegistrationValidationException(fieldErrors);
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Register API Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(AppUrl.forgotPassword),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
        }),
      );

      debugPrint('Forgot Password Status: ${response.statusCode}');
      debugPrint('Forgot Password Response: ${response.body}');

      final decoded = _decodeResponse(response);
      if (response.statusCode == 200 && decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Forgot Password API Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(AppUrl.resetPassword),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'otp': otp.trim(),
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      debugPrint('Reset Password Status: ${response.statusCode}');
      debugPrint('Reset Password Response: ${response.body}');

      final decoded = _decodeResponse(response);
      if (response.statusCode == 200 && decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Reset Password API Error: $e');
      rethrow;
    }
  }

  dynamic _decodeResponse(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'Server returned an invalid response (HTTP ${response.statusCode}).',
      );
    }
  }

  Map<String, List<String>> _extractFieldErrors(dynamic decoded) {
    if (decoded is! Map) return {};

    final rawErrors =
        decoded['errors'] is Map ? decoded['errors'] : decoded;
    if (rawErrors is! Map) return {};

    const metadataKeys = {
      'success',
      'message',
      'detail',
      'error',
      'errors',
    };

    final result = <String, List<String>>{};
    for (final entry in rawErrors.entries) {
      final key = entry.key.toString().trim().toLowerCase();
      if (metadataKeys.contains(key)) continue;

      final messages = _flattenErrorMessages(entry.value);
      if (messages.isNotEmpty) {
        result[key] = [...?result[key], ...messages];
      }
    }
    return result;
  }

  List<String> _flattenErrorMessages(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.expand(_flattenErrorMessages).toList();
    }
    if (value is Map) {
      final messages = <String>[];
      value.forEach((key, nestedValue) {
        final nested = _flattenErrorMessages(nestedValue);
        if (nested.isNotEmpty) {
          messages.addAll(nested);
        } else {
          messages.add('$key: $nestedValue');
        }
      });
      return messages;
    }
    final message = value.toString().trim();
    return message.isEmpty ? [] : [message];
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(AppUrl.verifyOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'otp': otp.trim(),
        }),
      );

      debugPrint('Verify OTP Status: ${response.statusCode}');
      debugPrint('Verify OTP Response: ${response.body}');

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(decoded);
      }
      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Verify OTP API Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resendOtp({
    required String email,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse(AppUrl.resendOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
        }),
      );

      debugPrint('Resend OTP Status: ${response.statusCode}');
      debugPrint('Resend OTP Response: ${response.body}');

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(decoded);
      }
      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Resend OTP API Error: $e');
      rethrow;
    }
  }

  String _getErrorMessage(dynamic response) {
    if (response is Map) {
      return response['error']?.toString() ??
          response['message']?.toString() ??
          response['detail']?.toString() ??
          response['errors']?.toString() ??
          'Something went wrong. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  void dispose() {
    _client.close();
  }
}

