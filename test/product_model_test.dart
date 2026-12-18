import 'package:flutter_test/flutter_test.dart';

import 'package:altrone_ecommerce/features/products/data/product_model.dart';

void main() {
  test('parses product fields and nested rating', () {
    final product = Product.fromJson({
      'id': 1,
      'title': 'Test product',
      'price': 12.5,
      'description': 'A product for testing.',
      'category': 'test',
      'image': 'https://example.com/product.png',
      'rating': {'rate': 4.2, 'count': 15},
    });

    expect(product.id, 1);
    expect(product.price, 12.5);
    expect(product.image, 'https://example.com/product.png');
    expect(product.rating?.rate, 4.2);
    expect(product.rating?.count, 15);
  });

  test('allows missing or incomplete rating data', () {
    final productWithoutRating = Product.fromJson(_productJson());
    final productWithIncompleteRating = Product.fromJson({
      ..._productJson(),
      'rating': {'rate': null},
    });

    expect(productWithoutRating.rating, isNull);
    expect(productWithIncompleteRating.rating?.rate, isNull);
    expect(productWithIncompleteRating.rating?.count, isNull);
  });

  test('throws a format exception when a required field is invalid', () {
    expect(
      () => Product.fromJson({..._productJson(), 'price': '12.5'}),
      throwsFormatException,
    );
  });
}

Map<String, dynamic> _productJson() => {
  'id': 1,
  'title': 'Test product',
  'price': 12.5,
  'description': 'A product for testing.',
  'category': 'test',
  'image': 'https://example.com/product.png',
};
