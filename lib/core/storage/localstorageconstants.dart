import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Centralized secure storage for authentication tokens.
///
/// Use this class from login and API services instead of storing tokens
/// separately in multiple places.
class LocalStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Save both tokens after a successful login.
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(
      key: _accessTokenKey,
      value: accessToken,
    );

    await _storage.write(
      key: _refreshTokenKey,
      value: refreshToken,
    );
  }

  /// Read the saved access token.
  static Future<String?> getAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  /// Read the saved refresh token.
  static Future<String?> getRefreshToken() {
    return _storage.read(key: _refreshTokenKey);
  }

  /// Remove both tokens during logout.
  static Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// Check whether an access token is currently stored.
  static Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
