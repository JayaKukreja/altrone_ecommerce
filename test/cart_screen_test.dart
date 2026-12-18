import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:altrone_ecommerce/features/cart/cart_provider.dart';
import 'package:altrone_ecommerce/features/cart/presentation/cart_screen.dart';
import 'package:altrone_ecommerce/features/products/data/product_model.dart';
import 'package:altrone_ecommerce/features/products/data/product_repository.dart';
import 'package:altrone_ecommerce/features/products/presentation/products_provider.dart';

void main() {
  testWidgets('cart displays products and updates quantity and totals', (
    WidgetTester tester,
  ) async {
    final productsProvider = await _createProductsProvider();
    final cartProvider = CartProvider()
      ..addProduct(_shirt.id)
      ..addProduct(_book.id)
      ..addProduct(_book.id);

    await _pumpCart(tester, productsProvider, cartProvider);

    expect(find.text(_shirt.title), findsOneWidget);
    expect(find.text(_book.title), findsOneWidget);
    expect(find.text('\$65.48'), findsNWidgets(2));
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase ${_book.title} quantity'));
    await tester.pump();
    expect(find.text('\$85.47'), findsNWidgets(2));
    expect(cartProvider.quantities[_book.id], 3);
    expect(cartProvider.itemCount, 4);

    await tester.tap(find.byTooltip('Decrease ${_book.title} quantity'));
    await tester.pump();
    expect(find.text('\$65.48'), findsNWidgets(2));
    expect(cartProvider.quantities[_book.id], 2);
    expect(cartProvider.itemCount, 3);

    await tester.tap(find.byTooltip('Remove ${_shirt.title}'));
    await tester.pump();
    expect(find.text(_shirt.title), findsNothing);
    expect(find.text('\$39.98'), findsNWidgets(3));
    expect(find.text('2'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Remove ${_book.title}'));
    await tester.pump();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(cartProvider.itemCount, 0);
  });

  testWidgets('decreasing a quantity of one removes the product', (
    WidgetTester tester,
  ) async {
    final productsProvider = await _createProductsProvider();
    final cartProvider = CartProvider()..addProduct(_shirt.id);

    await _pumpCart(tester, productsProvider, cartProvider);

    await tester.tap(find.byTooltip('Decrease ${_shirt.title} quantity'));
    await tester.pump();

    expect(cartProvider.quantities, isEmpty);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('empty cart offers continue shopping navigation', (
    WidgetTester tester,
  ) async {
    final productsProvider = await _createProductsProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: CartProvider()),
          ChangeNotifierProvider.value(value: productsProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CartScreen(),
                      ),
                    );
                  },
                  child: const Text('Open cart'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open cart'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
    await tester.tap(find.text('Continue Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Open cart'), findsOneWidget);
  });
}

Future<ProductsProvider> _createProductsProvider() async {
  final provider = ProductsProvider(_FakeProductRepository([_shirt, _book]));
  await provider.fetchProducts();
  return provider;
}

Future<void> _pumpCart(
  WidgetTester tester,
  ProductsProvider productsProvider,
  CartProvider cartProvider,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: productsProvider),
      ],
      child: const MaterialApp(home: CartScreen()),
    ),
  );
  await tester.pump();
}

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(this.products);

  final List<Product> products;

  @override
  Future<List<Product>> fetchProducts() async => products;
}

const _shirt = Product(
  id: 1,
  title: 'Linen Shirt',
  price: 25.5,
  description: 'A lightweight shirt.',
  category: 'clothing',
  image: 'https://example.com/shirt.png',
);

const _book = Product(
  id: 2,
  title: 'Flutter Book',
  price: 19.99,
  description: 'A programming book.',
  category: 'books',
  image: 'https://example.com/book.png',
);
