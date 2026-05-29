## TODO - Hive database migration

- [ ] Inspect remaining repositories (customer/order/expense) and model serializers
- [ ] Update `pubspec.yaml` dependencies (add Hive, remove sqflite if appropriate)
- [ ] Rewrite `lib/data/database/app_storage.dart` to use Hive boxes + settings helpers
- [ ] Rewrite repositories to use Hive boxes CRUD
- [ ] Ensure seeding logic checks Hive emptiness
- [ ] Run `flutter pub get`
- [ ] Run `flutter run` and verify login persistence + seed demo data

