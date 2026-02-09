import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:share_plus/share_plus.dart';
import '../../products/models/product.dart';
import '../../products/models/review.dart';
import '../../products/services/recommendation_service.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../core/widgets/bouncing_button.dart';
import '../widgets/add_review_dialog.dart';
import '../../../core/services/local_storage_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final List<Product> allProducts;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.allProducts,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Product _product;
  final LocalStorageService _localStorageService = LocalStorageService();

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  void _handleShare() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'مشاركة عبر',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('مشاركة رابط المنتج'),
              subtitle: const Text('فتح خيارات المشاركة في النظام'),
              onTap: () {
                Navigator.pop(context);
                Share.share(
                  'تفقد ${_product.name} بسعر \$${_product.price.toStringAsFixed(2)}! متاح الآن.',
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _handleAddReview() async {
    final result = await showDialog<Review>(
      context: context,
      builder: (context) => const AddReviewDialog(),
    );

    if (result != null) {
      // Create updated product with new review
      final updatedReviews = List<Review>.from(_product.reviews)..add(result);
      final updatedProduct = _product.copyWith(reviews: updatedReviews);

      setState(() {
        _product = updatedProduct;
      });

      // Update in local storage
      // Note: This assumes we have access to update strictly this product.
      // In a real app we'd call a service method to update just this item.
      // For now, we will update the list in LocalStorageService if possible,
      // but LocalStorageService currently only saves the whole list.
      // We need to fetch the list, update this item, and save back.
      _updateProductInStorage(updatedProduct);

      // Show confirmation
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('تم إرسال المراجعة'),
            content: const Text('شكراً لملاحظاتك!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('موافق'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _updateProductInStorage(Product updatedProduct) async {
    try {
      final products = await _localStorageService.getProducts();
      final index = products.indexWhere((p) => p.id == updatedProduct.id);
      if (index != -1) {
        products[index] = updatedProduct;
        await _localStorageService.saveProducts(products);
      }
    } catch (e) {
      debugPrint('Error updating product: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recommendationService = RecommendationService();
    final similarProducts = recommendationService.getSimilarProducts(
      _product,
      widget.allProducts,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _product.name,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: _handleShare),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Image (Hero wrapped)
            Hero(
              tag: 'product_${_product.id}',
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  image: _product.imagePath != null
                      ? DecorationImage(
                          image: FileImage(File(_product.imagePath!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _product.imagePath != null
                    ? (_product.imagePath!.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: _product.imagePath!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  ),
                            )
                          : Image.file(
                              File(_product.imagePath!),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ))
                    : const Center(
                        child: Icon(Icons.image, size: 100, color: Colors.grey),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _product.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '\$${_product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StarRating(
                        rating: _product.averageRating,
                        size: 20,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${_product.reviews.length} reviews)',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _product.category,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Specifications
                  _buildSpecificationRow(
                    context,
                    'العلامة التجارية',
                    _product.brand,
                  ),
                  _buildSpecificationRow(context, 'اللون', _product.color),
                  _buildSpecificationRow(context, 'المقاس', _product.size),
                  _buildSpecificationRow(
                    context,
                    'الكمية',
                    '${_product.quantity} متاح',
                  ),

                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Reviews Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المراجعات',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      BouncingButton(
                        onPressed: _handleAddReview,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'أضف مراجعة',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_product.reviews.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'No reviews yet. Be the first to review!',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ),
                    )
                  else
                    ..._product.reviews.map(
                      (review) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        color: Colors.grey[50],
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    review.userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${review.date.day}/${review.date.month}/${review.date.year}',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              StarRating(rating: review.rating, size: 16),
                              const SizedBox(height: 8),
                              Text(review.comment),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),

                  // Similar Products Section
                  if (similarProducts.isNotEmpty) ...[
                    Text(
                      'Similar Products',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 160,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: similarProducts.length,
                        itemBuilder: (context, index) {
                          final similar = similarProducts[index];
                          return Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 16),
                            child: GestureDetector(
                              onTap: () {
                                // Push new details screen
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailsScreen(
                                      product: similar,
                                      allProducts: widget.allProducts,
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Image with Hero
                                  Hero(
                                    tag: 'product_${similar.id}',
                                    // Note: Hero tags must be unique in tree.
                                    // If similar products are also in the background list or self, might clash if not careful.
                                    // But since we navigate to a NEW screen, it's usually fine.
                                    child: Container(
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(12),
                                        image: similar.imagePath != null
                                            ? DecorationImage(
                                                image: FileImage(
                                                  File(similar.imagePath!),
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: similar.imagePath == null
                                          ? const Center(
                                              child: Icon(
                                                Icons.image,
                                                color: Colors.grey,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    similar.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '\$${similar.price.toStringAsFixed(2)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationRow(
    BuildContext context,
    String label,
    String? value,
  ) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
