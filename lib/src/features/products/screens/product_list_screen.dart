import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/offline_banner.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_filter_dialog.dart';
import 'add_edit_product_screen.dart';
import 'product_details_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // Filter State
  RangeValues _currentPriceRange = const RangeValues(0, 10000);
  String? _selectedBrand;
  String? _selectedColor;
  String? _selectedSize;
  bool _isLoading = true;

  // Data
  final ProductService _productService = ProductService();

  @override
  void initState() {
    super.initState();
    _productService.init();
  }

  void _showFilterDialog(List<Product> allProducts) async {
    final availableBrands = allProducts
        .map((p) => p.brand)
        .where((b) => b != null)
        .cast<String>()
        .toSet()
        .toList();
    final availableColors = allProducts
        .map((p) => p.color)
        .where((c) => c != null)
        .cast<String>()
        .toSet()
        .toList();
    final availableSizes = allProducts
        .map((p) => p.size)
        .where((s) => s != null)
        .cast<String>()
        .toSet()
        .toList();

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductFilterDialog(
        currentPriceRange: _currentPriceRange,
        selectedBrand: _selectedBrand,
        selectedColor: _selectedColor,
        selectedSize: _selectedSize,
        availableBrands: availableBrands,
        availableColors: availableColors,
        availableSizes: availableSizes,
      ),
    );

    if (result != null) {
      setState(() {
        _currentPriceRange = result['priceRange'];
        _selectedBrand = result['brand'];
        _selectedColor = result['color'];
        _selectedSize = result['size'];
      });
    }
  }

  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد أنك تريد حذف "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              await _productService.deleteProduct(product.id);
              if (mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('تم حذف المنتج')));
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _navigateToAddEditProduct({Product? product}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(product: product),
      ),
    );

    if (result != null && result is Product) {
      if (product != null) {
        await _productService.updateProduct(result);
      } else {
        await _productService.addProduct(result);
      }
    }
  }

  List<Product> _applyFilters(List<Product> allProducts) {
    return allProducts.where((product) {
      final matchesPrice =
          product.price >= _currentPriceRange.start &&
          product.price <= _currentPriceRange.end;
      final matchesBrand =
          _selectedBrand == null || product.brand == _selectedBrand;
      final matchesColor =
          _selectedColor == null || product.color == _selectedColor;
      final matchesSize =
          _selectedSize == null || product.size == _selectedSize;

      return matchesPrice && matchesBrand && matchesColor && matchesSize;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Calculate active filter count
    int activeFilters = 0;
    if (_currentPriceRange.start > 0 || _currentPriceRange.end < 10000)
      activeFilters++;
    if (_selectedBrand != null) activeFilters++;
    if (_selectedColor != null) activeFilters++;
    if (_selectedSize != null) activeFilters++;

    return StreamBuilder<List<Product>>(
      stream: _productService.productsStream,
      initialData: _productService.products,
      builder: (context, snapshot) {
        final allProducts = snapshot.data ?? [];
        final displayProducts = _applyFilters(allProducts);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'المنتجات',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () => _showFilterDialog(allProducts),
                    tooltip: 'Filter Products',
                  ),
                  if (activeFilters > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          activeFilters.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: displayProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد منتجات.',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            if (activeFilters > 0)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _currentPriceRange = const RangeValues(
                                      0,
                                      10000,
                                    );
                                    _selectedBrand = null;
                                    _selectedColor = null;
                                    _selectedSize = null;
                                  });
                                },
                                child: const Text('مسح التصفية'),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: displayProducts.length,
                        itemBuilder: (context, index) {
                          final product = displayProducts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailsScreen(
                                      product: product,
                                      allProducts: allProducts,
                                    ),
                                  ),
                                );
                              },
                              contentPadding: const EdgeInsets.all(16),
                              leading: Hero(
                                tag: 'product_${product.id}',
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey[200],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: product.imagePath != null
                                      ? (product.imagePath!.startsWith('http')
                                            ? CachedNetworkImage(
                                                imageUrl: product.imagePath!,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    Container(
                                                      color: Colors.grey[200],
                                                      child: const Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      ),
                                                    ),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        const Icon(
                                                          Icons.broken_image,
                                                          color: Colors.grey,
                                                        ),
                                              )
                                            : Image.file(
                                                File(product.imagePath!),
                                                fit: BoxFit.cover,
                                              ))
                                      : const Icon(
                                          Icons.image,
                                          color: Colors.grey,
                                        ),
                                ),
                              ),
                              title: Text(
                                product.name,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.category,
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                  if (product.brand != null)
                                    Text(
                                      'العلامة التجارية: ${product.brand}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${product.price.toStringAsFixed(2)}  •  الكمية: ${product.quantity}',
                                    style: GoogleFonts.poppins(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => _navigateToAddEditProduct(
                                      product: product,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _deleteProduct(product),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _navigateToAddEditProduct(),
            backgroundColor: theme.colorScheme.primary,
            icon: const Icon(Icons.add),
            label: Text(
              'إضافة منتج',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }
}
