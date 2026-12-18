class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    this.rating,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final ProductRating? rating;

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingJson = _asStringKeyedMap(json['rating']);

    return Product(
      id: _requiredInt(json, 'id'),
      title: _requiredString(json, 'title'),
      price: _requiredDouble(json, 'price'),
      description: _requiredString(json, 'description'),
      category: _requiredString(json, 'category'),
      image: _requiredString(json, 'image'),
      rating: ratingJson == null ? null : ProductRating.fromJson(ratingJson),
    );
  }
}

class ProductRating {
  const ProductRating({this.rate, this.count});

  final double? rate;
  final int? count;

  factory ProductRating.fromJson(Map<String, dynamic> json) {
    final rate = json['rate'];
    final count = json['count'];

    return ProductRating(
      rate: rate is num ? rate.toDouble() : null,
      count: count is num ? count.toInt() : null,
    );
  }
}

Map<String, dynamic>? _asStringKeyedMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('Product field "$key" must be a string.');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toInt();
  }
  throw FormatException('Product field "$key" must be a number.');
}

double _requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('Product field "$key" must be a number.');
}
