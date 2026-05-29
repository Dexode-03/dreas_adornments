import 'dart:convert';

import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import '../../data/models/product_category.dart';
import 'product_file_image.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.cover,
    this.iconSize = 48,
  });

  final Product product;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    if (product.imageUrl.isEmpty) {
      return _placeholder(color);
    }

    if (product.imageUrl.startsWith('assets/')) {
      return Image.asset(
        product.imageUrl,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _placeholder(color),
      );
    }

    if (product.imageUrl.startsWith('data:image')) {
      final comma = product.imageUrl.indexOf(',');
      if (comma > -1) {
        return Image.memory(
          base64Decode(product.imageUrl.substring(comma + 1)),
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) => _placeholder(color),
        );
      }
    }

    return productFileImage(
      product.imageUrl,
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(color),
    );
  }

  Widget _placeholder(Color color) {
    return ColoredBox(
      color: color.withValues(alpha: 0.08),
      child: Center(
        child: Icon(
          _categoryIcon(product.category),
          size: iconSize,
          color: color,
        ),
      ),
    );
  }

  IconData _categoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.bracelet:
        return Icons.circle_outlined;
      case ProductCategory.keychain:
        return Icons.key_outlined;
      case ProductCategory.bouquet:
        return Icons.local_florist_outlined;
    }
  }
}
