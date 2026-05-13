import 'dart:convert';

class Expense {
  final String id;
  final double amount;
  final String note;
  final String category;
  final DateTime date;

  Expense({
    required this.id,
    required this.amount,
    required this.note,
    required this.category,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'amount': amount,
    'note': note,
    'category': category,
    'date': date.toIso8601String(),
  };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'],
    amount: map['amount'],
    note: map['note'],
    category: map['category'],
    date: DateTime.parse(map['date']),
  );

  static String encode(List<Expense> expenses) => json.encode(
    expenses.map<Map<String, dynamic>>((e) => e.toMap()).toList(),
  );

  static List<Expense> decode(String expenses) =>
    (json.decode(expenses) as List<dynamic>)
        .map<Expense>((item) => Expense.fromMap(item))
        .toList();
}
