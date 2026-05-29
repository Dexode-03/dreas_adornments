import '../database/app_storage.dart';
import '../models/business_order.dart';
import '../models/order_status.dart';

class OrderRepository {
  OrderRepository(this._storage);

  final AppStorage _storage;

  Future<List<BusinessOrder>> getAll() async {
    final values = _storage.ordersBox.values;
    final orders = values
        .map((e) => BusinessOrder.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<List<BusinessOrder>> getByCustomer(String customerId) async {
    final values = _storage.ordersBox.values;
    final orders = <BusinessOrder>[];
    for (final e in values) {
      final map = Map<String, dynamic>.from(e as Map);
      if (map['customerId'] == customerId) {
        orders.add(BusinessOrder.fromMap(map));
      }
    }

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<BusinessOrder?> getById(String id) async {
    final value = _storage.ordersBox.get(id);
    if (value == null) return null;
    return BusinessOrder.fromMap(Map<String, dynamic>.from(value as Map));
  }

  Future<void> insert(BusinessOrder order) async {
    // BusinessOrder.toMap() should already include lines.
    await _storage.ordersBox.put(order.id, order.toMap());
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    final existing = await getById(orderId);
    if (existing == null) return;

    final updated = existing.copyWith(status: status);
    await _storage.ordersBox.put(orderId, updated.toMap());
  }
}

