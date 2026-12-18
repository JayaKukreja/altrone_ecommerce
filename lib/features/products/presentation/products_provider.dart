import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/product_model.dart';
import '../data/product_repository.dart';

class ProductsProvider extends ChangeNotifier {
  static const _maxRetryAttempts = 3;
  static const _retryDelay = Duration(seconds: 1);

  ProductsProvider(this._repository);

  final ProductRepository _repository;
  final List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasFetched = false;
  Future<void>? _fetchRequest;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProducts() {
    if (_hasFetched) {
      return Future<void>.value();
    }

    final activeRequest = _fetchRequest;
    if (activeRequest != null) {
      return activeRequest;
    }

    final request = Future<void>.microtask(_loadProducts);
    _fetchRequest = request;
    return request;
  }

  Future<void> _loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    var retryAttempts = 0;
    try {
      while (true) {
        try {
          final products = await _repository.fetchProducts();
          _products
            ..clear()
            ..addAll(products);
          _hasFetched = true;
          return;
        } on ApiException catch (error) {
          if (!error.isRetryable || retryAttempts >= _maxRetryAttempts) {
            _errorMessage = error.message;
            return;
          }

          retryAttempts++;
          await Future<void>.delayed(_retryDelay);
        } on FormatException catch (error) {
          _errorMessage = error.message;
          return;
        }
      }
    } finally {
      _isLoading = false;
      _fetchRequest = null;
      notifyListeners();
    }
  }
}
