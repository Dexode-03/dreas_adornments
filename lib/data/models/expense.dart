class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    this.category = 'materials',
    this.notes = '',
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String notes;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
        'category': category,
        'notes': notes,
      };

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      category: map['category'] as String? ?? 'materials',
      notes: map['notes'] as String? ?? '',
    );
  }
}
