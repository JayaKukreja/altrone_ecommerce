import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:altrone_ecommerce/core/network/api_client.dart';

void main() {
  test('marks connection failures as retryable', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/products'),
      type: DioExceptionType.connectionTimeout,
    );

    expect(ApiException.fromDioException(error).isRetryable, isTrue);
  });

  test('marks server errors retryable but not client errors', () {
    final serverError = DioException(
      requestOptions: RequestOptions(path: '/products'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/products'),
        statusCode: 503,
      ),
    );
    final clientError = DioException(
      requestOptions: RequestOptions(path: '/products'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/products'),
        statusCode: 404,
      ),
    );

    expect(ApiException.fromDioException(serverError).isRetryable, isTrue);
    expect(ApiException.fromDioException(clientError).isRetryable, isFalse);
  });
}
