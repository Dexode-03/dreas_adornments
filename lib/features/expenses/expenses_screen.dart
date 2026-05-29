import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/expense.dart';
import '../../data/services/business_service.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/empty_state.dart';

const _uuid = Uuid();
const _materialCategories = [
  'Beads',
  'Charms',
  'Wires',
  'Flowers',
  'Packaging',
  'Tools',
  'Other',
];

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  Future<void> _addExpense(BuildContext context) async {
    final draft = await showDialog<_ExpenseDraft>(
      context: context,
      builder: (_) => const _ExpenseDialog(),
    );

    if (draft == null || draft.title.isEmpty || !context.mounted) return;

    final amount = double.tryParse(draft.amount) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    final state = context.read<AppState>();
    await state.business.addExpense(
      Expense(
        id: _uuid.v4(),
        title: draft.title,
        amount: amount,
        date: DateTime.now(),
        category: draft.category,
        notes: draft.notes,
      ),
    );
    await state.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final reports = state.reports;
        final monthTotal = state.expenses.where((e) {
          final now = DateTime.now();
          return e.date.year == now.year && e.date.month == now.month;
        }).fold<double>(0, (s, e) => s + e.amount);

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            heroTag: 'expenses-fab',
            onPressed: () => _addExpense(context),
            child: const Icon(Icons.add),
          ),
          body: RefreshIndicator(
            onRefresh: state.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.shopping_cart_outlined),
                    title: const Text('Materials this month'),
                    trailing: Text(
                      formatMoney(monthTotal),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (reports != null) _ReportsPanel(reports: reports),
                const SizedBox(height: 20),
                Text(
                  'Expense log',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (state.expenses.isEmpty)
                  EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'Track beads, paper, charms & supplies here.',
                    action: FilledButton(
                      onPressed: () => _addExpense(context),
                      child: const Text('Add expense'),
                    ),
                  )
                else
                  ...state.expenses.map(
                    (expense) => Dismissible(
                      key: ValueKey(expense.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red.shade100,
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                      onDismissed: (_) async {
                        await state.business.deleteExpense(expense.id);
                        await state.refresh();
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.inventory_2_outlined),
                          title: Text(expense.title),
                          subtitle: Text(
                            '${expense.category} - ${formatDate(expense.date)}${expense.notes.isNotEmpty ? ' - ${expense.notes}' : ''}',
                          ),
                          trailing: Text(
                            formatMoney(expense.amount),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReportsPanel extends StatelessWidget {
  const _ReportsPanel({required this.reports});

  final BusinessReports reports;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ReportCard(
          title: 'Best-selling products',
          empty: 'No completed sales yet.',
          children: [
            for (final item in reports.bestSellers.take(5))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(item.productName),
                subtitle: Text('${item.quantity} sold'),
                trailing: Text(formatMoney(item.sales)),
              ),
          ],
        ),
        _ReportCard(
          title: 'Profit per month',
          empty: 'No sales or material costs yet.',
          children: [
            for (final item in reports.monthlyProfits.take(6))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(formatMonth(item.month)),
                subtitle: Text(
                  'Sales ${formatMoney(item.sales)} - Materials ${formatMoney(item.materialCost)}',
                ),
                trailing: Text(
                  formatMoney(item.profit),
                  style: TextStyle(
                    color: item.profit >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        _ReportCard(
          title: 'Material cost by category',
          empty: 'No material expenses yet.',
          children: [
            for (final item in reports.materialCosts)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(item.label),
                trailing: Text(formatMoney(item.amount)),
              ),
          ],
        ),
        _ReportCard(
          title: 'Inventory movement logs',
          empty: 'No stock movement yet.',
          children: [
            for (final item in reports.inventoryMovements.take(8))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(item.productName),
                subtitle: Text('${item.reason} - ${formatDateTime(item.createdAt)}'),
                trailing: Text(
                  item.changeQty > 0 ? '+${item.changeQty}' : '${item.changeQty}',
                  style: TextStyle(
                    color: item.changeQty > 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.empty,
    required this.children,
  });

  final String title;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  empty,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ...children,
          ],
        ),
      ),
    );
  }
}

class _ExpenseDraft {
  const _ExpenseDraft({
    required this.title,
    required this.amount,
    required this.category,
    required this.notes,
  });

  final String title;
  final String amount;
  final String category;
  final String notes;
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog();

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _category = _materialCategories.first;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.pop(
      context,
      _ExpenseDraft(
        title: _titleController.text.trim(),
        amount: _amountController.text.trim(),
        category: _category,
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Material expense'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'What did you buy? *',
                hintText: 'Beads, paper, charms...',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Material type'),
              items: [
                for (final category in _materialCategories)
                  DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (PHP) *'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
