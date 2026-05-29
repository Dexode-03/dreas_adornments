import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/services/business_service.dart';

/// Lightweight, offline “AI-style” summary.
///
/// This intentionally does **not** call any external AI API. It generates a
/// readable summary from existing computed stats/reports.
class AiReportsSummaryCard extends StatelessWidget {
  const AiReportsSummaryCard({
    super.key,
    required this.stats,
    this.reports,
    this.lowStockCount,
  });

  /// Precomputed dashboard stats.
  final DashboardStats stats;

  /// Optional deeper reports.
  final BusinessReports? reports;

  final int? lowStockCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _buildSummary();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined,
                    color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  'Smart summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildSummary() {
    final lowStock = lowStockCount ?? stats.lowStockProducts.length;
    final pending = stats.pendingOrders.length;

    final bestSeller = reports?.bestSellers.isNotEmpty == true
        ? reports!.bestSellers.first
        : null;

    final topMonth = reports?.monthlyProfits.isNotEmpty == true
        ? reports!.monthlyProfits.first
        : null;

    final inventoryMovements = reports?.inventoryMovements.isNotEmpty == true
        ? reports!.inventoryMovements
        : null;

    final movementHint = (inventoryMovements?.isNotEmpty ?? false)
        ? inventoryMovements!.first
        : null;

    final lines = <String>[];

    final todaySales = formatMoney(stats.todaySales);
    lines.add('Today: ${stats.todayOrderCount} orders • $todaySales sales.');

    final risks = <String>[];
    if (lowStock > 0) {
      risks
          .add('$lowStock low-stock item${lowStock == 1 ? "" : "s"}');
    }
    if (pending > 0) {
      risks.add('$pending pending order${pending == 1 ? "" : "s"}');
    }

    if (risks.isEmpty) {
      lines.add('Everything looks healthy — no low stock and no pending orders.');
    } else {
      lines.add('Watchlist: ${risks.join(' + ')}.');
    }

    if (bestSeller != null) {
      lines.add(
        'Best seller right now: ${bestSeller.productName} (${bestSeller.quantity} units).',
      );
    }

    if (topMonth != null) {
      lines.add(
        'Top month: ${topMonth.month.month}/${topMonth.month.year} • Profit ${formatMoney(topMonth.profit)}.',
      );
    }

    if (movementHint != null) {
      final sign = movementHint.changeQty > 0 ? '+' : '';
      lines.add(
        'Latest stock change: ${movementHint.productName} $sign${movementHint.changeQty} (${movementHint.reason}).',
      );
    }

    return lines.join('\n');
  }
}

