import 'package:flutter/foundation.dart';

import '../products/data/product_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, int> _quantitiesByProductId = {};

  Map<int, int> get quantities => Map.unmodifiable(_quantitiesByProductId);
  int get itemCount => _quantitiesByProductId.values.fold(
    0,
    (total, quantity) => total + quantity,
  );

  void addProduct(int productId) {
    _quantitiesByProductId.update(
      productId,
      (quantity) => quantity + 1,
      ifAbsent: () => 1,
    );
    notifyListeners();
  }

  void decreaseProduct(int productId) {
    final quantity = _quantitiesByProductId[productId];
    if (quantity == null) {
      return;
    }

    if (quantity <= 1) {
      _quantitiesByProductId.remove(productId);
    } else {
      _quantitiesByProductId[productId] = quantity - 1;
    }
    notifyListeners();
  }

  void removeProduct(int productId) {
    if (_quantitiesByProductId.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clearCart() {
    if (_quantitiesByProductId.isEmpty) {
      return;
    }
    _quantitiesByProductId.clear();
    notifyListeners();
  }

  double subtotalFor(Iterable<Product> products) {
    final pricesById = {
      for (final product in products) product.id: product.price,
    };
    return _quantitiesByProductId.entries.fold(
      0,
      (subtotal, entry) =>
          subtotal + (pricesById[entry.key] ?? 0) * entry.value,
    );
  }
}
