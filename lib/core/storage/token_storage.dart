import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _authTokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() {
    return _storage.read(key: _authTokenKey);
  }

  Future<void> saveToken(String token) {
    return _storage.write(key: _authTokenKey, value: token);
  }

  Future<void> clearToken() {
    return _storage.delete(key: _authTokenKey);
  }
}
