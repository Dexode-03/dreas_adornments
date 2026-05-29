import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/product.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/product_image.dart';
import 'record_order_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  Future<void> _openInstagram() async {
    final handle = AppConstants.instagramHandle.replaceAll('@', '');
    final uri = Uri.parse('https://www.instagram.com/$handle/');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AspectRatio(
            aspectRatio: 1.2,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ProductImage(product: product, iconSize: 64),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            formatMoney(product.price),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 8),
          Text(product.category.label),
          const SizedBox(height: 4),
          Text(
            product.isOutOfStock
                ? 'Out of stock'
                : 'In stock: ${product.stock}',
            style: TextStyle(
              color: product.isLowStock ? Colors.orange : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          Text(product.description),
          if (product.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final tag in product.tags)
                  Chip(label: Text(tag), visualDensity: VisualDensity.compact),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openInstagram,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Instagram'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.isOutOfStock
                      ? null
                      : () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecordOrderScreen(
                                preselectedProduct: product,
                              ),
                            ),
                          );
                          if (context.mounted) {
                            await context.read<AppState>().refresh();
                          }
                        },
                  icon: const Icon(Icons.add),
                  label: const Text('Record order'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
