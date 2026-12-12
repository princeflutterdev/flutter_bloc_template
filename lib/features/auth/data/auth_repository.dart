import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_user.dart';

class AuthRepository {
  AuthRepository(this._dio, this._tokenStorage);

  // Retained for live API integration once endpoints are connected.
  // ignore: unused_field
  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<AuthUser?> restoreSession() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      // TODO: Replace with live /me endpoint.
      return const AuthUser(
        id: 'user-1',
        email: 'user@example.com',
        name: 'Template User',
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      // TODO: Replace with live /auth/login endpoint.
      await Future<void>.delayed(const Duration(milliseconds: 600));

      if (password.trim().length < 6) {
        throw const ApiException(
          message: 'Password must be at least 6 characters.',
          statusCode: 400,
        );
      }

      await _tokenStorage.saveToken('mock_access_token');

      final displayName = email.split('@').first;
      return AuthUser(
        id: 'user-1',
        email: email.trim(),
        name: displayName.isEmpty ? 'Template User' : displayName,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}
