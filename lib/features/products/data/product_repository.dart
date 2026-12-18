import '../../../core/network/api_client.dart';
import 'product_model.dart';

class ProductRepository {
  ProductRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Product>> fetchProducts() async {
    final response = await _apiClient.get('/products');
    if (response is! List) {
      throw const FormatException(
        'Expected the products response to be a list.',
      );
    }

    return List<Product>.unmodifiable(
      response.map((item) {
        if (item is Map<String, dynamic>) {
          return Product.fromJson(item);
        }
        if (item is Map) {
          final json = item.map(
            (key, value) => MapEntry(key.toString(), value),
          );
          return Product.fromJson(json);
        }
        throw const FormatException(
          'Each product in the response must be an object.',
        );
      }),
    );
  }
}
