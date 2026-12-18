import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'features/cart/cart_provider.dart';
import 'features/products/data/product_repository.dart';
import 'features/products/presentation/product_list_screen.dart';
import 'features/products/presentation/products_provider.dart';

class AltroneApp extends StatelessWidget {
  const AltroneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProductsProvider>(
          create: (_) =>
              ProductsProvider(ProductRepository(apiClient: ApiClient())),
        ),
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Altrone E-commerce',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3659A2)),
          scaffoldBackgroundColor: const Color(0xFFF7F8FA),
          useMaterial3: true,
        ),
        home: const ProductListScreen(),
      ),
    );
  }
}
