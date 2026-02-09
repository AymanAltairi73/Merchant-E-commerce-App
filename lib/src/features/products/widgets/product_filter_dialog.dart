import 'package:flutter/material.dart';

class ProductFilterDialog extends StatefulWidget {
  final RangeValues currentPriceRange;
  final String? selectedBrand;
  final String? selectedColor;
  final String? selectedSize;
  final List<String> availableBrands;
  final List<String> availableColors;
  final List<String> availableSizes;

  const ProductFilterDialog({
    super.key,
    required this.currentPriceRange,
    this.selectedBrand,
    this.selectedColor,
    this.selectedSize,
    required this.availableBrands,
    required this.availableColors,
    required this.availableSizes,
  });

  @override
  State<ProductFilterDialog> createState() => _ProductFilterDialogState();
}

class _ProductFilterDialogState extends State<ProductFilterDialog> {
  late RangeValues _priceRange;
  String? _brand;
  String? _color;
  String? _size;

  @override
  void initState() {
    super.initState();
    _priceRange = widget.currentPriceRange;
    _brand = widget.selectedBrand;
    _color = widget.selectedColor;
    _size = widget.selectedSize;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('تصفية المنتجات', style: theme.textTheme.titleLarge),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Price Range
          Text('نطاق السعر', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 1000,
            divisions: 20,
            labels: RangeLabels(
              '\$${_priceRange.start.round()}',
              '\$${_priceRange.end.round()}',
            ),
            onChanged: (values) {
              setState(() {
                _priceRange = values;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\$${_priceRange.start.round()}'),
              Text('\$${_priceRange.end.round()}'),
            ],
          ),
          const SizedBox(height: 24),

          // Brand
          if (widget.availableBrands.isNotEmpty) ...[
            Text('العلامة التجارية', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.availableBrands.map((brand) {
                final isSelected = _brand == brand;
                return ChoiceChip(
                  label: Text(brand),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _brand = selected ? brand : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Color
          if (widget.availableColors.isNotEmpty) ...[
            Text('اللون', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.availableColors.map((color) {
                final isSelected = _color == color;
                return ChoiceChip(
                  label: Text(color),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _color = selected ? color : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Size
          if (widget.availableSizes.isNotEmpty) ...[
            Text('المقاس', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.availableSizes.map((size) {
                final isSelected = _size == size;
                return ChoiceChip(
                  label: Text(size),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _size = selected ? size : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Reset
                    Navigator.pop(context, {
                      'priceRange': const RangeValues(0, 1000),
                      'brand': null,
                      'color': null,
                      'size': null,
                    });
                  },
                  child: const Text('إعادة تعيين'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      'priceRange': _priceRange,
                      'brand': _brand,
                      'color': _color,
                      'size': _size,
                    });
                  },
                  child: const Text('تطبيق التصفية'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
