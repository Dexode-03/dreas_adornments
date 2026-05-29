import '../database/app_storage.dart';
import '../models/expense.dart';

class ExpenseRepository {
  ExpenseRepository(this._storage);

  final AppStorage _storage;

  Future<List<Expense>> getAll() async {
    final rows = _storage.expensesBox.values;
    final list = rows
        .map((row) => Expense.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> insert(Expense expense) async {
    await _storage.expensesBox.put(expense.id, expense.toMap());
  }

  Future<void> delete(String id) async {
    await _storage.expensesBox.delete(id);
  }
}

