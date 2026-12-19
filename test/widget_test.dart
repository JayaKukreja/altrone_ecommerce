import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:altrone_ecommerce/features/cart/cart_provider.dart';
import 'package:altrone_ecommerce/features/products/data/product_model.dart';
import 'package:altrone_ecommerce/features/products/data/product_repository.dart';
import 'package:altrone_ecommerce/features/products/presentation/product_list_screen.dart';
import 'package:altrone_ecommerce/features/products/presentation/product_details_screen.dart';
import 'package:altrone_ecommerce/features/products/presentation/products_provider.dart';

void main() {
  testWidgets('listing displays products, filters, and adds to cart', (
    WidgetTester tester,
  ) async {
    final productsProvider = ProductsProvider(
      _FakeProductRepository([_shirt, _book]),
    );
    final cartProvider = CartProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: productsProvider),
          ChangeNotifierProvider.value(value: cartProvider),
        ],
        child: MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: const ProductListScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Altrone Store'), findsOneWidget);
    expect(find.text(_shirt.title), findsOneWidget);
    expect(find.text(_book.title), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Clothing'), findsOneWidget);

    await tester.tap(find.text('Clothing'));
    await tester.pump();
    expect(find.text(_shirt.title), findsOneWidget);
    expect(find.text(_book.title), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'linen');
    await tester.pump();
    expect(find.text(_shirt.title), findsOneWidget);

    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    expect(cartProvider.itemCount, 1);
    expect(cartProvider.quantities[_shirt.id], 1);
    expect(find.text('Altrone Store'), findsOneWidget);

    await tester.tap(find.byTooltip('Shopping cart'));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text(_shirt.title), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Altrone Store'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('product card opens details and details can add to cart', (
    WidgetTester tester,
  ) async {
    final productsProvider = ProductsProvider(_FakeProductRepository([_shirt]));
    final cartProvider = CartProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: productsProvider),
          ChangeNotifierProvider.value(value: cartProvider),
        ],
        child: MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: const ProductListScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text(_shirt.title));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(find.text(_shirt.category), findsOneWidget);
    expect(find.text('\$25.50'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(12 reviews)'), findsOneWidget);
    expect(find.text(_shirt.description), findsOneWidget);

    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Add to cart').last);
    await tester.pump();
    expect(cartProvider.itemCount, 1);
    expect(find.text('${_shirt.title} added to cart'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Altrone Store'), findsOneWidget);
  });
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
  rating: ProductRating(rate: 4.5, count: 12),
);

const _book = Product(
  id: 2,
  title: 'Flutter Book',
  price: 19.99,
  description: 'A programming book.',
  category: 'books',
  image: 'https://example.com/book.png',
);
