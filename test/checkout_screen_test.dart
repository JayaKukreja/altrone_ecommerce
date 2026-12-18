import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:altrone_ecommerce/features/cart/cart_provider.dart';
import 'package:altrone_ecommerce/features/cart/presentation/cart_screen.dart';
import 'package:altrone_ecommerce/features/checkout/presentation/checkout_screen.dart';
import 'package:altrone_ecommerce/features/products/data/product_model.dart';
import 'package:altrone_ecommerce/features/products/data/product_repository.dart';
import 'package:altrone_ecommerce/features/products/presentation/products_provider.dart';

void main() {
  testWidgets('empty checkout shows a return-to-shopping state', (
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
                        builder: (_) => const CheckoutScreen(),
                      ),
                    );
                  },
                  child: const Text('Open Checkout'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Checkout'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Full Name'), findsNothing);
    await tester.tap(find.text('Continue Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Open Checkout'), findsOneWidget);
  });

  testWidgets('validates required fields and email, phone, and PIN formats', (
    WidgetTester tester,
  ) async {
    final (cartProvider, productsProvider) = await _createCartAndProducts();
    await _pumpCheckout(tester, cartProvider, productsProvider);

    await tester.tap(find.text('Place Order'));
    await tester.pump();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your phone number.'), findsOneWidget);
    expect(find.text('Please enter your delivery address.'), findsOneWidget);
    expect(find.text('Please enter your city.'), findsOneWidget);
    expect(find.text('Please enter your state.'), findsOneWidget);
    expect(find.text('Please enter your PIN code.'), findsOneWidget);
    expect(cartProvider.itemCount, 1);

    await _enterValidDetails(tester, email: 'not-an-email');
    await tester.tap(find.text('Place Order'));
    await tester.pump();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    await _enterField(tester, 'emailField', 'jane@example.com');
    await _enterField(tester, 'phoneField', '12345');
    await tester.tap(find.text('Place Order'));
    await tester.pump();
    expect(
      find.text('Phone number must contain exactly 10 digits.'),
      findsOneWidget,
    );

    await _enterField(tester, 'phoneField', '9876543210');
    await _enterField(tester, 'pinCodeField', '12345');
    await tester.tap(find.text('Place Order'));
    await tester.pump();
    expect(
      find.text('PIN code must contain exactly 6 digits.'),
      findsOneWidget,
    );
    expect(cartProvider.itemCount, 1);
  });

  testWidgets(
    'places mock order, clears cart, and returns to product listing',
    (WidgetTester tester) async {
      final (cartProvider, productsProvider) = await _createCartAndProducts(
        quantity: 2,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: cartProvider),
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
                    child: const Text('Product Listing'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Product Listing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proceed to Checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Number of items'), findsOneWidget);
      expect(find.text('\$45.50'), findsNWidgets(2));

      await _enterValidDetails(tester);
      await tester.tap(find.text('Place Order'));
      await tester.pumpAndSettle();

      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.text('Jane Doe'), findsOneWidget);
      expect(
        find.text('42 Sample Street\nSpringfield, State 123456'),
        findsOneWidget,
      );
      expect(find.text('\$45.50'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data != null &&
              RegExp(r'^ALT-\d+$').hasMatch(widget.data!),
        ),
        findsOneWidget,
      );
      expect(cartProvider.itemCount, 0);
      expect(cartProvider.quantities, isEmpty);

      await tester.ensureVisible(find.text('Continue Shopping'));
      await tester.tap(find.text('Continue Shopping'));
      await tester.pumpAndSettle();
      expect(find.text('Product Listing'), findsOneWidget);
    },
  );
}

Future<(CartProvider, ProductsProvider)> _createCartAndProducts({
  int quantity = 1,
}) async {
  final cartProvider = CartProvider();
  for (var index = 0; index < quantity; index++) {
    cartProvider.addProduct(_product.id);
  }
  return (cartProvider, await _createProductsProvider());
}

Future<ProductsProvider> _createProductsProvider() async {
  final provider = ProductsProvider(_FakeProductRepository([_product]));
  await provider.fetchProducts();
  return provider;
}

Future<void> _pumpCheckout(
  WidgetTester tester,
  CartProvider cartProvider,
  ProductsProvider productsProvider,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: productsProvider),
      ],
      child: const MaterialApp(home: CheckoutScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _enterValidDetails(
  WidgetTester tester, {
  String email = 'jane@example.com',
}) async {
  await _enterField(tester, 'fullNameField', 'Jane Doe');
  await _enterField(tester, 'emailField', email);
  await _enterField(tester, 'phoneField', '9876543210');
  await _enterField(tester, 'addressField', '42 Sample Street');
  await _enterField(tester, 'cityField', 'Springfield');
  await _enterField(tester, 'stateField', 'State');
  await _enterField(tester, 'pinCodeField', '123456');
}

Future<void> _enterField(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(this.products);

  final List<Product> products;

  @override
  Future<List<Product>> fetchProducts() async => products;
}

const _product = Product(
  id: 1,
  title: 'Sample Product',
  price: 22.75,
  description: 'A product for checkout testing.',
  category: 'test',
  image: 'https://example.com/product.png',
);
