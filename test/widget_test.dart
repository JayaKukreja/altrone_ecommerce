import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:altrone_ecommerce/app.dart';
import 'package:altrone_ecommerce/features/cart/cart_provider.dart';
import 'package:altrone_ecommerce/features/products/presentation/products_provider.dart';

void main() {
  testWidgets('app starts with Material 3 and app-level providers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AltroneApp());

    expect(find.text('Storefront coming soon.'), findsOneWidget);
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);

    final context = tester.element(find.text('Storefront coming soon.'));
    expect(
      Provider.of<ProductsProvider>(context, listen: false).products,
      isEmpty,
    );
    expect(Provider.of<CartProvider>(context, listen: false).itemCount, 0);
  });
}
