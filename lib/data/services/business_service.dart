import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../models/business_order.dart';
import '../models/customer.dart';
import '../models/expense.dart';
import '../models/order_line.dart';
import '../models/order_status.dart';
import '../models/product.dart';
import '../repositories/customer_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/product_repository.dart';

const _uuid = Uuid();

class DashboardStats {
  const DashboardStats({
    required this.todayOrderCount,
    required this.todaySales,
    required this.monthExpenses,
    required this.lowStockProducts,
    required this.pendingOrders,
  });

  final int todayOrderCount;
  final double todaySales;
  final double monthExpenses;
  final List<Product> lowStockProducts;
  final List<BusinessOrder> pendingOrders;
}

class BestSellingProduct {
  const BestSellingProduct({
    required this.productName,
    required this.quantity,
    required this.sales,
  });

  final String productName;
  final int quantity;
  final double sales;
}

class MonthlyProfit {
  const MonthlyProfit({
    required this.month,
    required this.sales,
    required this.materialCost,
  });

  final DateTime month;
  final double sales;
  final double materialCost;
  double get profit => sales - materialCost;
}

class MaterialCostBreakdown {
  const MaterialCostBreakdown({
    required this.label,
    required this.amount,
  });

  final String label;
  final double amount;
}

class InventoryMovementLog {
  const InventoryMovementLog({
    required this.productName,
    required this.changeQty,
    required this.reason,
    required this.createdAt,
  });

  final String productName;
  final int changeQty;
  final String reason;
  final DateTime createdAt;
}

class BusinessReports {
  const BusinessReports({
    required this.bestSellers,
    required this.monthlyProfits,
    required this.materialCosts,
    required this.inventoryMovements,
  });

  final List<BestSellingProduct> bestSellers;
  final List<MonthlyProfit> monthlyProfits;
  final List<MaterialCostBreakdown> materialCosts;
  final List<InventoryMovementLog> inventoryMovements;
}

class BusinessService {
  BusinessService({
    required ProductRepository products,
    required CustomerRepository customers,
    required OrderRepository orders,
    required ExpenseRepository expenses,
  })  : _products = products,
        _customers = customers,
        _orders = orders,
        _expenses = expenses;

  final ProductRepository _products;
  final CustomerRepository _customers;
  final OrderRepository _orders;
  final ExpenseRepository _expenses;

  Future<List<Product>> getProducts() => _products.getAll();

  Future<void> addProduct(Product product) => _products.insert(product);

  Future<void> updateProduct(Product product) => _products.update(product);

  Future<void> deleteProduct(String id) => _products.delete(id);

  Future<List<Customer>> getCustomers() => _customers.getAll();

  Future<List<BusinessOrder>> getOrders() => _orders.getAll();

  Future<List<Expense>> getExpenses() => _expenses.getAll();

  Future<BusinessReports> getReports() async {
    final orders = await _orders.getAll();
    final expenses = await _expenses.getAll();

    final bestSellerMap = <String, ({int quantity, double sales})>{};
    final monthlySales = <DateTime, double>{};
    for (final order in orders.where((o) => o.status == OrderStatus.completed)) {
      final month = DateTime(order.createdAt.year, order.createdAt.month);
      monthlySales[month] = (monthlySales[month] ?? 0) + order.total;
      for (final line in order.lines) {
        final current = bestSellerMap[line.productName];
        bestSellerMap[line.productName] = (
          quantity: (current?.quantity ?? 0) + line.quantity,
          sales: (current?.sales ?? 0) + line.subtotal,
        );
      }
    }

    final monthlyMaterials = <DateTime, double>{};
    final materialCosts = <String, double>{};
    for (final expense in expenses) {
      final month = DateTime(expense.date.year, expense.date.month);
      monthlyMaterials[month] = (monthlyMaterials[month] ?? 0) + expense.amount;
      final label = expense.category.isEmpty ? 'Other' : expense.category;
      materialCosts[label] = (materialCosts[label] ?? 0) + expense.amount;
    }

    final months = {...monthlySales.keys, ...monthlyMaterials.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    final movementRows = await _products.getInventoryMovements();

    return BusinessReports(
      bestSellers: bestSellerMap.entries
          .map(
            (entry) => BestSellingProduct(
              productName: entry.key,
              quantity: entry.value.quantity,
              sales: entry.value.sales,
            ),
          )
          .toList()
        ..sort((a, b) => b.quantity.compareTo(a.quantity)),
      monthlyProfits: months
          .map(
            (month) => MonthlyProfit(
              month: month,
              sales: monthlySales[month] ?? 0,
              materialCost: monthlyMaterials[month] ?? 0,
            ),
          )
          .toList(),
      materialCosts: materialCosts.entries
          .map(
            (entry) => MaterialCostBreakdown(
              label: entry.key,
              amount: entry.value,
            ),
          )
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount)),
      inventoryMovements: movementRows
          .map(
            (row) => InventoryMovementLog(
              productName: row['productName'] as String,
              changeQty: row['changeQty'] as int,
              reason: row['reason'] as String,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                row['createdAt'] as int,
              ),
            ),
          )
          .toList(),
    );
  }

  Future<List<BusinessOrder>> getCustomerOrders(String customerId) =>
      _orders.getByCustomer(customerId);

  Future<DashboardStats> getDashboardStats() async {
    final now = DateTime.now();
    final orders = await _orders.getAll();
    final expenses = await _expenses.getAll();
    final lowStock = await _products.getLowStock();

    final todayOrders = orders.where((o) => isSameDay(o.createdAt, now));
    final todaySales = todayOrders
        .where((o) => o.status == OrderStatus.completed)
        .fold<double>(0, (sum, o) => sum + o.total);

    final monthExpenses = expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold<double>(0, (sum, e) => sum + e.amount);

    final pending = orders
        .where((o) => o.status == OrderStatus.pending)
        .take(5)
        .toList();

    return DashboardStats(
      todayOrderCount: todayOrders.length,
      todaySales: todaySales,
      monthExpenses: monthExpenses,
      lowStockProducts: lowStock,
      pendingOrders: pending,
    );
  }

  Future<void> addCustomer(Customer customer) => _customers.insert(customer);

  Future<void> updateCustomer(Customer customer) => _customers.update(customer);

  Future<void> deleteCustomer(String id) => _customers.delete(id);

  Future<void> addExpense(Expense expense) => _expenses.insert(expense);

  Future<void> deleteExpense(String id) => _expenses.delete(id);

  Future<void> createOrder({
    required String? customerId,
    required List<OrderLine> lines,
    String notes = '',
    String deliveryNotes = '',
    bool deductStock = true,
  }) async {
    final order = BusinessOrder(
      id: _uuid.v4(),
      customerId: customerId,
      lines: lines,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      notes: notes,
      deliveryNotes: deliveryNotes,
    );
    await _orders.insert(order);

    if (deductStock) {
      for (final line in lines) {
        final product = await _products.getById(line.productId);
        if (product != null) {
          final newStock = (product.stock - line.quantity).clamp(0, 9999);
          await _products.updateStock(product.id, newStock);
          await _products.logInventoryMovement(
            product: product.copyWith(stock: newStock),
            changeQty: -line.quantity,
            reason: 'Order ${order.id}',
          );
        }
      }
    }
  }

  Future<void> completeOrder(String orderId) async {
    await _orders.updateStatus(orderId, OrderStatus.completed);
  }

  Future<void> cancelOrder(String orderId) async {
    await _orders.updateStatus(orderId, OrderStatus.cancelled);
  }

  Future<Customer> findOrCreateCustomer({
    required String name,
    String phone = '',
    String instagram = '',
  }) async {
    final all = await _customers.getAll();
    final match = all.where(
      (c) =>
          c.name.toLowerCase() == name.toLowerCase() ||
          (phone.isNotEmpty && c.phone == phone),
    );
    if (match.isNotEmpty) return match.first;

    final customer = Customer(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      instagram: instagram,
      createdAt: DateTime.now(),
    );
    await _customers.insert(customer);
    return customer;
  }
}
