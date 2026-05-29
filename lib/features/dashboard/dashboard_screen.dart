import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/business_order.dart';
import '../../data/models/product.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/product_image.dart';
import '../../shared/widgets/ai_reports_summary_card.dart';
import '../../shared/widgets/stat_card.dart';
import '../../shared/widgets/status_chip.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onGoToInventory});

  final VoidCallback? onGoToInventory;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading && !state.isReady) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = state.dashboard;
        if (stats == null) {
          return const Center(child: Text('No data yet'));
        }

        return RefreshIndicator(
          onRefresh: state.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              _hero(context),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: "Today's orders",
                      value: '${stats.todayOrderCount}',
                      icon: Icons.shopping_bag_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: "Today's sales",
                      value: formatMoney(stats.todaySales),
                      icon: Icons.payments_outlined,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _MoneyGraphCard(
                sales: stats.todaySales,
                materials: stats.monthExpenses,
              ),
              const SizedBox(height: 12),
              // Offline “AI-style” dashboard summary (no external calls).
              AiReportsSummaryCard(
                stats: stats,
                reports: state.reports,
              ),
              const SizedBox(height: 24),

              _sectionHeader(context, 'Low stock', stats.lowStockProducts.length),
              const SizedBox(height: 8),
              if (stats.lowStockProducts.isEmpty)
                const _PlainTile(
                  icon: Icons.check_circle_outline,
                  title: 'All stocked up!',
                  subtitle: 'No items below threshold.',
                  iconColor: Colors.green,
                )
              else
                ...stats.lowStockProducts.map(
                  (product) => _LowStockTile(product: product),
                ),
              const SizedBox(height: 24),
              _sectionHeader(context, 'Pending orders', stats.pendingOrders.length),
              const SizedBox(height: 8),
              if (stats.pendingOrders.isEmpty)
                EmptyState(
                  icon: Icons.inbox_outlined,
                  message: 'No pending orders today.',
                  action: onGoToInventory != null
                      ? OutlinedButton(
                          onPressed: onGoToInventory,
                          child: const Text('RECORD ORDER'),
                        )
                      : null,
                )
              else
                ...stats.pendingOrders.map(
                  (order) => _PendingOrderTile(
                    order: order,
                    products: state.products,
                    onTap: () => _showOrderActions(context, state, order.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _hero(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.2,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/dashboard_illustration.png',
                  fit: BoxFit.contain,
                ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: Icon(
                    Icons.favorite,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            child: Column(
              children: [
                Text(
                  AppConstants.appName,
                  style: AppTheme.brandLogoStyle.copyWith(
                    fontSize: 34,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.tagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.6,
              ),
        ),
        if (count > 0)
          Text(
            '$count',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                ),
          ),
      ],
    );
  }

  Future<void> _showOrderActions(
    BuildContext context,
    AppState state,
    String orderId,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await state.business.completeOrder(orderId);
                    await state.refresh();
                  },
                  icon: const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                  ),
                  label: const Text('Complete'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogCtx) => AlertDialog(
                        title: const Text('Cancel order?'),
                        content: const Text(
                          'This action cannot be undone.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogCtx, false),
                            child: const Text('No'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(dialogCtx, true),
                            child: const Text('Yes'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed != true || !context.mounted) return;

                    Navigator.pop(ctx);
                    await state.business.cancelOrder(orderId);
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
              ],
            ),
          ),
        );
      },
    );
  }
}


class _MoneyGraphCard extends StatelessWidget {
  const _MoneyGraphCard({
    required this.sales,
    required this.materials,
  });

  final double sales;
  final double materials;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = [sales, materials, 1.0].reduce((a, b) => a > b ? a : b);
    final salesRatio = sales / maxValue;
    final materialRatio = materials / maxValue;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales & material cost',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 14),
            _GraphBar(
              label: 'Today sales',
              value: formatMoney(sales),
              ratio: salesRatio,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            _GraphBar(
              label: 'Month materials',
              value: formatMoney(materials),
              ratio: materialRatio,
              color: Colors.orange.shade700,
            ),
          ],
        ),
      ),
    );
  }
}

class _GraphBar extends StatelessWidget {
  const _GraphBar({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(value, style: theme.textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0).toDouble(),
            minHeight: 12,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _LowStockTile extends StatelessWidget {
  const _LowStockTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _ProductThumb(product: product),
        title: Text(product.name),
        subtitle: Text('${product.stock} left (alert at ${product.lowStockThreshold})'),
        trailing: Text(formatMoney(product.price)),
      ),
    );
  }
}

class _PendingOrderTile extends StatelessWidget {
  const _PendingOrderTile({
    required this.order,
    required this.products,
    required this.onTap,
  });

  final BusinessOrder order;
  final List<Product> products;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstLine = order.lines.isEmpty ? null : order.lines.first;
    Product? product;
    if (firstLine != null) {
      for (final candidate in products) {
        if (candidate.id == firstLine.productId) {
          product = candidate;
          break;
        }
      }
    }
    final title = firstLine?.productName ?? 'Pending order';
    final itemSummary = order.lines.length == 1
        ? '${firstLine?.quantity ?? 0} item'
        : '${order.lines.length} item types';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: product == null
            ? const _FallbackThumb(icon: Icons.shopping_bag_outlined)
            : _ProductThumb(product: product),
        title: Text(title),
        subtitle: Text('$itemSummary - ${formatDateTime(order.createdAt)}'),
        trailing: SizedBox(
          width: 96,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(order.total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              StatusChip(status: order.status),
            ],
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  const _ProductThumb({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ProductImage(product: product),
      ),
    );
  }
}

class _FallbackThumb extends StatelessWidget {
  const _FallbackThumb({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 56,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}

class _PlainTile extends StatelessWidget {
  const _PlainTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}
