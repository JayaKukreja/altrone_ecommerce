import 'package:dio/dio.dart';

class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://fakestoreapi.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
              responseType: ResponseType.json,
            ),
          );

  final Dio _dio;

  Future<Object?> get(String path) async {
    try {
      final response = await _dio.get<Object?>(path);
      return response.data;
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.isRetryable = false});

  final String message;
  final int? statusCode;
  final bool isRetryable;

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final isRetryable = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse =>
        statusCode != null && statusCode >= 500 && statusCode < 600,
      _ => false,
    };
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout => 'The connection timed out.',
      DioExceptionType.sendTimeout => 'The request timed out while sending.',
      DioExceptionType.receiveTimeout => 'The server took too long to respond.',
      DioExceptionType.transformTimeout =>
        'The response could not be processed in time.',
      DioExceptionType.badCertificate =>
        'The secure connection could not be verified.',
      DioExceptionType.badResponse =>
        'The server returned an error (HTTP ${statusCode ?? 'unknown'}).',
      DioExceptionType.cancel => 'The request was cancelled.',
      DioExceptionType.connectionError => 'Unable to connect to the server.',
      DioExceptionType.unknown => 'An unexpected network error occurred.',
    };

    return ApiException(
      message,
      statusCode: statusCode,
      isRetryable: isRetryable,
    );
  }

  @override
  String toString() => message;
}
