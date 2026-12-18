import 'package:flutter_test/flutter_test.dart';

import 'package:altrone_ecommerce/core/network/api_client.dart';
import 'package:altrone_ecommerce/features/products/data/product_repository.dart';

void main() {
  test('fetches and parses a list of products', () async {
    final apiClient = _FakeApiClient([
      {
        'id': 1,
        'title': 'Test product',
        'price': 12.5,
        'description': 'A product for testing.',
        'category': 'test',
        'image': 'https://example.com/product.png',
      },
    ]);
    final repository = ProductRepository(apiClient: apiClient);

    final products = await repository.fetchProducts();

    expect(apiClient.requestedPath, '/products');
    expect(products, hasLength(1));
    expect(products.single.title, 'Test product');
  });

  test('rejects a response that is not a product list', () {
    final repository = ProductRepository(
      apiClient: _FakeApiClient({'data': []}),
    );

    expect(repository.fetchProducts(), throwsFormatException);
  });
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient(this.response);

  final Object? response;
  String? requestedPath;

  @override
  Future<Object?> get(String path) async {
    requestedPath = path;
    return response;
  }
}
