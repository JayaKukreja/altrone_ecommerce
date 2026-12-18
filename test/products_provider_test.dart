import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:altrone_ecommerce/core/network/api_client.dart';
import 'package:altrone_ecommerce/features/products/data/product_model.dart';
import 'package:altrone_ecommerce/features/products/data/product_repository.dart';
import 'package:altrone_ecommerce/features/products/presentation/products_provider.dart';

void main() {
  test('shares an active request and caches a successful fetch', () async {
    final response = Completer<List<Product>>();
    var fetchCount = 0;
    final provider = ProductsProvider(
      _FakeProductRepository(() {
        fetchCount++;
        return response.future;
      }),
    );

    final firstRequest = provider.fetchProducts();
    final secondRequest = provider.fetchProducts();

    await Future<void>.delayed(Duration.zero);
    expect(fetchCount, 1);
    expect(provider.isLoading, isTrue);

    response.complete([_product]);
    await Future.wait([firstRequest, secondRequest]);

    expect(provider.products, [_product]);
    expect(provider.isLoading, isFalse);
    await provider.fetchProducts();
    expect(fetchCount, 1);
  });

  test('sets an error on failure and permits a retry', () async {
    var fetchCount = 0;
    final provider = ProductsProvider(
      _FakeProductRepository(() async {
        fetchCount++;
        if (fetchCount == 1) {
          throw const ApiException('Unable to connect to the server.');
        }
        return [_product];
      }),
    );

    await provider.fetchProducts();
    expect(provider.errorMessage, 'Unable to connect to the server.');
    expect(provider.isLoading, isFalse);

    await provider.fetchProducts();
    expect(provider.errorMessage, isNull);
    expect(provider.products, [_product]);
    expect(fetchCount, 2);
  });

  test(
    'retries retryable failures three times, then allows a later fetch',
    () async {
      var fetchCount = 0;
      final provider = ProductsProvider(
        _FakeProductRepository(() async {
          fetchCount++;
          if (fetchCount <= 4) {
            throw const ApiException(
              'The server returned an error.',
              isRetryable: true,
            );
          }
          return [_product];
        }),
      );

      await provider.fetchProducts();

      expect(fetchCount, 4);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, 'The server returned an error.');

      await provider.fetchProducts();

      expect(fetchCount, 5);
      expect(provider.errorMessage, isNull);
      expect(provider.products, [_product]);
    },
  );

  test('does not retry format errors', () async {
    var fetchCount = 0;
    final provider = ProductsProvider(
      _FakeProductRepository(() async {
        fetchCount++;
        throw const FormatException('Invalid product data.');
      }),
    );

    await provider.fetchProducts();

    expect(fetchCount, 1);
    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, 'Invalid product data.');
  });
}

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(this.onFetch);

  final Future<List<Product>> Function() onFetch;

  @override
  Future<List<Product>> fetchProducts() => onFetch();
}

const _product = Product(
  id: 1,
  title: 'Test product',
  price: 12.5,
  description: 'A product for testing.',
  category: 'test',
  image: 'https://example.com/product.png',
);
