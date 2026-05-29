import 'package:flutter/material.dart';

import 'app.dart';
import 'data/database/app_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.instance.init();
  runApp(const DreasAdornmentsApp());
}
