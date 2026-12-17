import 'package:flutter/foundation.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, int> _quantitiesByProductId = {};

  Map<int, int> get quantities => Map.unmodifiable(_quantitiesByProductId);
  int get itemCount => _quantitiesByProductId.values.fold(
    0,
    (total, quantity) => total + quantity,
  );
}
