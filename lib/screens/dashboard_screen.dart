import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../services/quick_input_parser.dart';
import '../providers/expense_provider.dart';
import '../widgets/finlog_header.dart';
import '../widgets/top_tab_bar.dart';
import '../widgets/budget_card.dart';
import '../widgets/expense_item.dart';
import 'expense_list_screen.dart';
import 'afford_screen.dart';
import 'split_screen.dart';
import 'pin_lock_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final TextEditingController _inputController = TextEditingController();

  void _showQuickInput() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Quick Log',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _inputController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g. "200 Uber" or "15 chach"',
                  filled: true,
                  fillColor: FinLogTheme.lightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (val) {
                  final parsed = QuickInputParser.parse(val);
                  ref.read(expenseProvider.notifier).addExpense(
                        parsed.amount,
                        parsed.description,
                        parsed.category,
                      );
                  _inputController.clear();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Spent: ₹${parsed.amount} for ${parsed.description} 👍'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseProvider);
    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == DateTime.now().month && e.date.year == DateTime.now().year)
        .fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Column(
        children: [
          const FinLogHeader(),
          // Removing TopTabBar as requested to focus on bottom nav in main_screen
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BudgetCard(spent: totalSpentThisMonth, totalBudget: 10000),
                  const SizedBox(height: 24),
                  _buildAIInsight(expenses),
                  const SizedBox(height: 24),
                  const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (expenses.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Text('No expenses recorded yet.', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ...expenses.take(5).map((e) => ExpenseItem(
                          title: e.note,
                          category: e.category,
                          time: "Today",
                          amount: e.amount,
                          icon: _getCategoryIcon(e.category),
                        )),
                  const SizedBox(height: 100), // Space for FAB
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showQuickInput,
        backgroundColor: const Color(0xFFFFD60A),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // Rounded cube shape
        ),
        child: const Icon(Icons.add, color: Colors.black, size: 32), // '+' symbol
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food': return Icons.fastfood_outlined;
      case 'Travel': return Icons.directions_car_outlined;
      case 'Shopping': return Icons.shopping_bag_outlined;
      default: return Icons.receipt_long_outlined;
    }
  }

  Widget _buildAIInsight(List<dynamic> expenses) {
    String insight = "Add some expenses to get AI insights!";
    if (expenses.isNotEmpty) {
      final foodExpenses = expenses.where((e) => e.category == 'Food').length;
      if (foodExpenses > 2) {
        insight = "You spent a lot on food today 😬. Maybe cook dinner tonight?";
      } else {
        insight = "Your spending looks healthy today. Keep it up! 👍";
      }
    }

    return Card(
      elevation: 0,
      color: FinLogTheme.primaryYellow.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: FinLogTheme.primaryYellow, width: 1)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Text('AI COMPANION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '“$insight”',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
