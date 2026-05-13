import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import 'package:uuid/uuid.dart';

final storageServiceProvider = Provider((ref) => StorageService());

final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<Expense>>((ref) {
  return ExpenseNotifier(ref.watch(storageServiceProvider));
});

class ExpenseNotifier extends StateNotifier<List<Expense>> {
  final StorageService _storage;
  ExpenseNotifier(this._storage) : super([]) {
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    state = await _storage.getExpenses();
  }

  Future<void> addExpense(double amount, String note, String category) async {
    final newExpense = Expense(
      id: const Uuid().v4(),
      amount: amount,
      note: note,
      category: category,
      date: DateTime.now(),
    );
    state = [newExpense, ...state];
    await _storage.saveExpenses(state);
  }
}
