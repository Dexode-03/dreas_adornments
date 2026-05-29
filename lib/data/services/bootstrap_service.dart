import 'package:uuid/uuid.dart';

import '../models/business_order.dart';
import '../models/customer.dart';
import '../models/expense.dart';
import '../models/order_line.dart';
import '../models/order_status.dart';
import '../repositories/customer_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/product_repository.dart';

const _uuid = Uuid();

class BootstrapService {
  BootstrapService({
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

  Future<void> initialize() async {
    await _products.seedIfEmpty();
    await _seedDemoBusinessDataIfEmpty();
  }

  Future<void> _seedDemoBusinessDataIfEmpty() async {
    final customers = await _customers.getAll();
    if (customers.isNotEmpty) return;

    final now = DateTime.now();
    final c1 = Customer(
      id: _uuid.v4(),
      name: 'Mia Santos',
      phone: '09171234567',
      instagram: '@mia.s',
      createdAt: now.subtract(const Duration(days: 14)),
    );
    final c2 = Customer(
      id: _uuid.v4(),
      name: 'Jake Rivera',
      phone: '09981234567',
      createdAt: now.subtract(const Duration(days: 7)),
    );
    await _customers.insert(c1);
    await _customers.insert(c2);

    final products = await _products.getAll();
    if (products.length < 2) return;

    await _orders.insert(
      BusinessOrder(
        id: _uuid.v4(),
        customerId: c1.id,
        status: OrderStatus.completed,
        createdAt: DateTime(now.year, now.month, now.day, 10, 30),
        lines: [
          OrderLine(
            productId: products[0].id,
            productName: products[0].name,
            unitPrice: products[0].price,
            quantity: 2,
          ),
        ],
        notes: 'Meet at cafeteria',
      ),
    );
    await _orders.insert(
      BusinessOrder(
        id: _uuid.v4(),
        customerId: c2.id,
        status: OrderStatus.pending,
        createdAt: DateTime(now.year, now.month, now.day, 14, 0),
        lines: [
          OrderLine(
            productId: products[2].id,
            productName: products[2].name,
            unitPrice: products[2].price,
            quantity: 1,
            notes: 'Letter M',
          ),
        ],
      ),
    );

    await _expenses.insert(
      Expense(
        id: _uuid.v4(),
        title: 'Beads & charms restock',
        amount: 450,
        date: now.subtract(const Duration(days: 3)),
        category: 'materials',
      ),
    );
    await _expenses.insert(
      Expense(
        id: _uuid.v4(),
        title: 'Colored paper pack',
        amount: 180,
        date: now.subtract(const Duration(days: 1)),
        category: 'materials',
      ),
    );
  }
}
