import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(
          message: 'Connection timed out. Please try again.',
          statusCode: statusCode,
        );
      case DioExceptionType.sendTimeout:
        return ApiException(
          message: 'Request send timed out. Please try again.',
          statusCode: statusCode,
        );
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Server took too long to respond. Please try again.',
          statusCode: statusCode,
        );
      case DioExceptionType.transformTimeout:
        return ApiException(
          message: 'Response processing timed out. Please try again.',
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection. Please check your network.',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return ApiException(
          message: 'Request was cancelled.',
          statusCode: statusCode,
        );
      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'Unable to verify server certificate.',
          statusCode: statusCode,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          message: _extractResponseMessage(error.response?.data, statusCode),
          statusCode: statusCode,
        );
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message ?? 'An unexpected network error occurred.',
          statusCode: statusCode,
        );
    }
  }

  static String _extractResponseMessage(Object? data, int? statusCode) {
    if (data is Map<dynamic, dynamic>) {
      final rawMessage = data['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        return rawMessage;
      }
    }

    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return 'Invalid request. Please check your input.';
        case 401:
          return 'Your session has expired. Please sign in again.';
        case 403:
          return 'You do not have permission to perform this action.';
        case 404:
          return 'The requested resource was not found.';
        case 500:
          return 'Server error. Please try again later.';
      }
      return 'Request failed with status code $statusCode.';
    }

    return 'An unexpected error occurred.';
  }

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}
