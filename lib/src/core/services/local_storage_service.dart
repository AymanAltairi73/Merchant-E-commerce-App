import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/products/models/product.dart';

class LocalStorageService {
  static const String _productsKey = 'cached_products';

  // Singleton
  static final LocalStorageService _instance = LocalStorageService._internal();

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  Future<void> saveProducts(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      products.map((p) => p.toMap()).toList(),
    );
    await prefs.setString(_productsKey, encodedData);
  }

  Future<List<Product>> getProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_productsKey);

    if (encodedData == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(encodedData);
      return decodedList.map((item) => Product.fromMap(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveSingleProduct(Product product) async {
    final products = await getProducts();
    final index = products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      products[index] = product;
    } else {
      products.add(product);
    }
    await saveProducts(products);
  }
}
