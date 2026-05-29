import 'package:flutter/foundation.dart';

import '../data/database/app_storage.dart';
import '../data/models/business_order.dart';
import '../data/models/customer.dart';
import '../data/models/expense.dart';
import '../data/models/product.dart';
import '../data/repositories/customer_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/services/bootstrap_service.dart';
import '../data/services/business_service.dart';

class AppState extends ChangeNotifier {
  AppState() {
    final storage = AppStorage.instance;
    _business = BusinessService(
      products: ProductRepository(storage),
      customers: CustomerRepository(storage),
      orders: OrderRepository(storage),
      expenses: ExpenseRepository(storage),
    );
    _bootstrap = BootstrapService(
      products: ProductRepository(storage),
      customers: CustomerRepository(storage),
      orders: OrderRepository(storage),
      expenses: ExpenseRepository(storage),
    );
  }

  late final BusinessService _business;
  late final BootstrapService _bootstrap;

  bool _ready = false;
  bool _loading = false;
  String? _error;
  bool _isLoggedIn = false;

  List<Product> products = [];
  List<Customer> customers = [];
  List<BusinessOrder> orders = [];
  List<Expense> expenses = [];
  DashboardStats? dashboard;
  BusinessReports? reports;

  bool get isReady => _ready;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;
  BusinessService get business => _business;

  Future<void> initialize() async {
    if (_ready) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _bootstrap.initialize();
      await refresh();
      _isLoggedIn = await AppStorage.instance.getBoolSetting('isLoggedIn');
      _ready = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (username.trim() == 'admin' && password == 'admin') {
      _isLoggedIn = true;
      await AppStorage.instance.putBoolSetting('isLoggedIn', true);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    await AppStorage.instance.putBoolSetting('isLoggedIn', false);
    notifyListeners();
  }

  Future<void> refresh() async {
    products = await _business.getProducts();
    customers = await _business.getCustomers();
    orders = await _business.getOrders();
    expenses = await _business.getExpenses();
    dashboard = await _business.getDashboardStats();
    reports = await _business.getReports();
    notifyListeners();
  }
}
