import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppStorage {
  AppStorage._();
  static final AppStorage instance = AppStorage._();

  bool _initialized = false;

  late final Box settingsBox;
  late final Box productsBox;
  late final Box customersBox;
  late final Box ordersBox;
  late final Box expensesBox;
  late final Box inventoryMovementsBox;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    if (!kIsWeb) {
      // Ensure legacy relative folder exists if the app previously wrote there.
      final legacy = io.Directory(
        '${io.Directory.current.path}${io.Platform.pathSeparator}data',
      );
      if (!legacy.existsSync()) {
        legacy.createSync(recursive: true);
      }
    }

    settingsBox = await Hive.openBox('settings');
    productsBox = await Hive.openBox('products');
    customersBox = await Hive.openBox('customers');
    ordersBox = await Hive.openBox('orders');
    expensesBox = await Hive.openBox('expenses');
    inventoryMovementsBox = await Hive.openBox('inventory_movements');

    _initialized = true;
  }

  bool getBoolSetting(String key, {bool defaultValue = false}) {
    final v = settingsBox.get(key);
    if (v == null) return defaultValue;
    if (v is bool) return v;
    if (v is String) return v == 'true';
    return defaultValue;
  }

  Future<void> putBoolSetting(String key, bool value) async {
    await settingsBox.put(key, value);
  }
}

