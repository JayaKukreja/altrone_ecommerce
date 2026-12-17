import 'package:flutter/foundation.dart';

import '../data/product_model.dart';

class ProductsProvider extends ChangeNotifier {
final List<Product> _products = [];
bool _isLoading = false;
String? _errorMessage;

List<Product> get products => List.unmodifiable(_products);
bool get isLoading => _isLoading;
String? get errorMessage => _errorMessage;

void setProducts(List<Product> products) {
  _products
    ..clear()
    ..addAll(products);
  notifyListeners();
}

void setLoading(bool isLoading) {
  _isLoading = isLoading;
  notifyListeners();
}

void setErrorMessage(String? errorMessage) {
  _errorMessage = errorMessage;
  notifyListeners();
}
}
