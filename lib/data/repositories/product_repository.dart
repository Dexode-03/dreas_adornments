import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

import '../database/app_storage.dart';
import '../models/product.dart';

class ProductRepository {
  ProductRepository(this._storage);

  final AppStorage _storage;

  Future<void> seedIfEmpty() async {
    if (_storage.productsBox.isNotEmpty) return;

    final json = await rootBundle.loadString('assets/data/products_seed.json');
    final list = jsonDecode(json) as List<dynamic>;
    for (final item in list) {
      final product = Product.fromJson(item as Map<String, dynamic>);
      await insert(product, logMovement: false);
    }
  }

  Future<List<Product>> getAll() async {
    final values = _storage.productsBox.values;
    final products = values
        .map((e) => Product.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  Future<Product?> getById(String id) async {
    final value = _storage.productsBox.get(id);
    if (value == null) return null;
    return Product.fromMap(Map<String, dynamic>.from(value as Map));
  }

  Future<List<Product>> getLowStock() async {
    final products = await getAll();
    return products.where((p) => p.isLowStock).toList();
  }

  Future<void> insert(Product product, {bool logMovement = true}) async {
    await _storage.productsBox.put(product.id, product.toMap());

    if (logMovement && product.stock > 0) {
      await logInventoryMovement(
        product: product,
        changeQty: product.stock,
        reason: 'Initial stock',
      );
    }
  }

  Future<void> updateStock(String productId, int newStock) async {
    final product = await getById(productId);
    if (product == null) return;

    final updated = product.copyWith(stock: newStock);
    await update(updated);
  }

  Future<void> update(Product product) async {
    final previous = await getById(product.id);
    await _storage.productsBox.put(product.id, product.toMap());

    if (previous != null && previous.stock != product.stock) {
      await logInventoryMovement(
        product: product,
        changeQty: product.stock - previous.stock,
        reason: 'Stock adjustment',
      );
    }
  }

  Future<void> delete(String id) async {
    await _storage.productsBox.delete(id);
  }

  Future<void> logInventoryMovement({
    required Product product,
    required int changeQty,
    required String reason,
  }) async {
    if (changeQty == 0) return;

    // Hive box key must be known; use an increasing integer as key.
    final key = DateTime.now().microsecondsSinceEpoch.toString();

    await _storage.inventoryMovementsBox.put(key, {
      'productId': product.id,
      'productName': product.name,
      'changeQty': changeQty,
      'reason': reason,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getInventoryMovements() async {
    final values = _storage.inventoryMovementsBox.values;
    final list = values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    list.sort((a, b) => (b['createdAt'] as int).compareTo(a['createdAt'] as int));
    return list.take(100).toList();
  }
}

