import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/customer.dart';
import '../../data/models/order_status.dart';
import '../../data/models/product.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_image.dart';
import '../../shared/widgets/status_chip.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customer});

  final Customer customer;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<void> _load() async {
    await context.read<AppState>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.customer;

    return Scaffold(
      appBar: AppBar(title: Text(customer.name)),
      body: FutureBuilder(
        future: _loadFuture,
        builder: (context, _) {
          return Consumer<AppState>(
            builder: (context, state, _) {
              final orders =
                  state.orders.where((o) => o.customerId == customer.id).toList();
              final totalSpent = orders
                  .where((o) => o.status == OrderStatus.completed)
                  .fold<double>(0, (s, o) => s + o.total);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (customer.phone.isNotEmpty)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.phone_outlined),
                              title: Text(customer.phone),
                            ),
                          if (customer.instagram.isNotEmpty)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.alternate_email),
                              title: Text(customer.instagram),
                            ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: Text(
                              'Customer since ${formatDate(customer.createdAt)}',
                            ),
                          ),
                          const Divider(),
                          Text(
                            'Lifetime sales: ${formatMoney(totalSpent)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Order history',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (orders.isEmpty)
                    const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: 'No orders for this customer yet.',
                    )
                  else
                    ...orders.map(
                      (order) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ExpansionTile(
                          title: Text(formatMoney(order.total)),
                          subtitle: Text(formatDateTime(order.createdAt)),
                          trailing: StatusChip(status: order.status),
                          children: [
                            for (final line in order.lines)
                              _OrderLineTile(
                                product: _findProduct(
                                  state.products,
                                  line.productId,
                                ),
                                productName: line.productName,
                                notes: line.notes,
                                quantity: line.quantity,
                                unitPrice: line.unitPrice,
                              ),
                            if (order.notes.isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                child: Text('Note: ${order.notes}'),
                              ),
                            if (order.status == OrderStatus.pending)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () async {
                                          await state.business
                                              .completeOrder(order.id);
                                          await state.refresh();
                                        },
                                        icon: const Icon(
                                          Icons.check_circle_outline,
                                          size: 18,
                                        ),
                                        label: const Text('Complete'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          final confirmed =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title:
                                                  const Text('Cancel order?'),
                                              content: const Text(
                                                'This action cannot be undone.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          ctx, false),
                                                  child: const Text('No'),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          ctx, true),
                                                  child: const Text('Yes'),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirmed != true ||
                                              !context.mounted) return;
                                          await state.business
                                              .cancelOrder(order.id);
                                          await state.refresh();
                                        },
                                        icon: const Icon(
                                          Icons.cancel_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Cancel'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red.shade700,
                                          side: BorderSide(
                                            color: Colors.red.shade300,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Product? _findProduct(List<Product> products, String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}

class _OrderLineTile extends StatelessWidget {
  const _OrderLineTile({
    required this.product,
    required this.productName,
    required this.notes,
    required this.quantity,
    required this.unitPrice,
  });

  final Product? product;
  final String productName;
  final String notes;
  final int quantity;
  final double unitPrice;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: product == null
          ? const _FallbackThumb()
          : SizedBox(
              width: 44,
              height: 44,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: ProductImage(product: product!),
              ),
            ),
      title: Text(productName),
      subtitle: notes.isNotEmpty ? Text(notes) : null,
      trailing: Text('$quantity x ${formatMoney(unitPrice)}'),
    );
  }
}

class _FallbackThumb extends StatelessWidget {
  const _FallbackThumb();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 44,
      height: 44,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(Icons.inventory_2_outlined, color: color, size: 20),
      ),
    );
  }
}
