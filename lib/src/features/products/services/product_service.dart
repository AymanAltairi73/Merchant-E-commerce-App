import 'dart:async';
import '../../../core/services/local_storage_service.dart';
import '../../gamification/services/gamification_service.dart';
import '../models/product.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  final LocalStorageService _storage = LocalStorageService();
  final GamificationService _gamification = GamificationService();

  final _productsController = StreamController<List<Product>>.broadcast();
  Stream<List<Product>> get productsStream => _productsController.stream;

  List<Product> _products = [];
  List<Product> get products => List.unmodifiable(_products);

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    _products = await _storage.getProducts();
    if (_products.isEmpty) {
      _products = _getMockProducts();
      await _storage.saveProducts(_products);
    }
    _productsController.add(_products);
    _isInitialized = true;
  }

  Future<void> addProduct(Product product) async {
    _products.add(product);
    await _storage.saveProducts(_products);
    _productsController.add(_products);
    _gamification.checkAction('add_product');
  }

  Future<void> updateProduct(Product updatedProduct) async {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      await _storage.saveProducts(_products);
      _productsController.add(_products);
    }
  }

  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    await _storage.saveProducts(_products);
    _productsController.add(_products);
  }

  List<Product> _getMockProducts() {
    return [
      Product(
        id: '101',
        name: 'فستان صيفي مزهّر',
        category: 'ملابس نسائية',
        price: 49.99,
        quantity: 25,
        brand: 'زارا',
        color: 'متعدد الألوان',
        size: 'M',
        imagePath:
            'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
      ),
      Product(
        id: '102',
        name: 'بلوزة حريرية أنيقة',
        category: 'ملابس نسائية',
        price: 89.50,
        quantity: 15,
        brand: 'إتش آند إم',
        color: 'أبيض',
        size: 'S',
        imagePath:
            'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
      ),
      Product(
        id: '103',
        name: 'جاكيت جينز',
        category: 'ملابس نسائية',
        price: 120.00,
        quantity: 40,
        brand: 'ليفايز',
        color: 'أزرق',
        size: 'L',
        imagePath:
            'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
      ),
      Product(
        id: '104',
        name: 'تنورة بخصر عالي',
        category: 'ملابس نسائية',
        price: 45.00,
        quantity: 30,
        brand: 'مانجو',
        color: 'أسود',
        size: 'M',
        imagePath:
            'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
      ),
      Product(
        id: '105',
        name: 'فستان سهرة',
        category: 'ملابس نسائية',
        price: 250.00,
        quantity: 5,
        brand: 'ديور',
        color: 'أحمر',
        size: 'S',
        imagePath:
            'https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1000&auto=format&fit=crop',
      ),
      Product(
        id: '106',
        name: 'كنزة صوفية كاجوال',
        category: 'ملابس نسائية',
        price: 55.00,
        quantity: 60,
        brand: 'غوتشي',
        color: 'بيج',
        size: 'M',
        imagePath:
            'https://images.unsplash.com/photo-1576566588028-4147f3842f27?q=80&w=1000&auto=format&fit=crop',
      ),
    ];
  }
}
