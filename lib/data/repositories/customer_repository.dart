import 'package:hive/hive.dart';

import '../database/app_storage.dart';
import '../models/customer.dart';

class CustomerRepository {
  CustomerRepository(this._storage);

  final AppStorage _storage;

  Future<List<Customer>> getAll() async {
    final values = _storage.customersBox.values;
    final customers = values
        .map((e) => Customer.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    customers.sort((a, b) => a.name.compareTo(b.name));
    return customers;
  }

  Future<Customer?> getById(String id) async {
    final value = _storage.customersBox.get(id);
    if (value == null) return null;
    return Customer.fromMap(Map<String, dynamic>.from(value as Map));
  }

  Future<void> insert(Customer customer) async {
    await _storage.customersBox.put(customer.id, customer.toMap());
  }

  Future<void> update(Customer customer) async {
    await insert(customer);
  }

  Future<void> delete(String id) async {
    await _storage.customersBox.delete(id);
  }
}

