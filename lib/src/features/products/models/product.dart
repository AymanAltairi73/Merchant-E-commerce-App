import 'review.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final int quantity;
  final String? imagePath;
  final String? brand;
  final String? color;
  final String? size;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.imagePath,
    this.brand,
    this.color,
    this.size,
    this.reviews = const [],
  });

  double get averageRating {
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold(0.0, (sum, review) => sum + review.rating);
    return total / reviews.length;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'imagePath': imagePath,
      'brand': brand,
      'color': color,
      'size': size,
      'reviews': reviews.map((r) => r.toMap()).toList(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'],
      imagePath: map['imagePath'],
      brand: map['brand'],
      color: map['color'],
      size: map['size'],
      reviews: map['reviews'] != null
          ? (map['reviews'] as List).map((r) => Review.fromMap(r)).toList()
          : [],
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    int? quantity,
    String? imagePath,
    String? brand,
    String? color,
    String? size,
    List<Review>? reviews,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imagePath: imagePath ?? this.imagePath,
      brand: brand ?? this.brand,
      color: color ?? this.color,
      size: size ?? this.size,
      reviews: reviews ?? this.reviews,
    );
  }
}
