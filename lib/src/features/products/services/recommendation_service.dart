import 'dart:math';
import '../models/product.dart';

class RecommendationService {
  // Singleton pattern
  static final RecommendationService _instance =
      RecommendationService._internal();

  factory RecommendationService() {
    return _instance;
  }

  RecommendationService._internal();

  /// Returns a list of products that are similar to the given [currentProduct].
  /// Similarity is based on Category and Brand.
  List<Product> getSimilarProducts(
    Product currentProduct,
    List<Product> allProducts,
  ) {
    return allProducts.where((p) {
      if (p.id == currentProduct.id) return false; // Exclude itself

      // Similarity criteria: Same Category AND (Same Brand OR Same Color)
      // We can adjust weightings here.
      bool sameCategory = p.category == currentProduct.category;
      bool sameBrand =
          currentProduct.brand != null && p.brand == currentProduct.brand;

      return sameCategory || sameBrand;
    }).toList();
  }

  /// Returns a list of "Recommended" products based on simulated behavior (e.g. Trending).
  /// In a real app, this would come from an API based on user history.
  List<Product> getRecommendedProducts(List<Product> allProducts) {
    if (allProducts.isEmpty) return [];

    final random = Random();
    // Shuffle and take top 3 for "Trending" simulation
    final shuffled = List<Product>.from(allProducts)..shuffle(random);
    return shuffled.take(3).toList();
  }

  /// Simulates fetching a "New" recommendation notification
  Future<Product?> checkForNewRecommendation(List<Product> allProducts) async {
    if (allProducts.isEmpty) return null;
    await Future.delayed(const Duration(seconds: 2)); // Simulate API delay
    final random = Random();
    // Return a random product as a "New Arrival" or "Just for You"
    return allProducts[random.nextInt(allProducts.length)];
  }
}
