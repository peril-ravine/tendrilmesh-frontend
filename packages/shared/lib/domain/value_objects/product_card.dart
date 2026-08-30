library trellis_shared.domain.value_objects;

/// Product card value object
class ProductCard {
  final String price;
  final String condition;
  final String availability;

  ProductCard({
    required this.price,
    required this.condition,
    required this.availability,
  });

  factory ProductCard.fromJson(Map<String, dynamic> json) {
    return ProductCard(
      price: json['price'] as String? ?? '',
      condition: json['condition'] as String? ?? 'new',
      availability: json['availability'] as String? ?? 'in_stock',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'condition': condition,
      'availability': availability,
    };
  }
}
