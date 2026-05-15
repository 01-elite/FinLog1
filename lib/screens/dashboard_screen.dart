import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../services/quick_input_parser.dart';
import '../providers/expense_provider.dart';
import '../providers/goal_provider.dart';
import '../widgets/finlog_header.dart';
import '../widgets/budget_card.dart';
import '../widgets/expense_item.dart';
import 'chat_screen.dart';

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
    final goal = ref.watch(goalProvider);
    
    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == DateTime.now().month && e.date.year == DateTime.now().year)
        .fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Column(
        children: [
          const FinLogHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (goal != null) _buildGoalReminder(goal, totalSpentThisMonth),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 100),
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
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, color: Colors.black, size: 32),
      ),
    );
  }

  Widget _buildGoalReminder(dynamic goal, double spent) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.track_changes, color: Color(0xFFFFD60A), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saving for: ${goal.title}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Target: ₹${goal.targetAmount.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => ref.read(goalProvider.notifier).clearGoal(),
            icon: const Icon(Icons.close, color: Colors.white54, size: 18),
          )
        ],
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
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
      child: Card(
        elevation: 0,
        color: FinLogTheme.primaryYellow.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: FinLogTheme.primaryYellow, width: 1)),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 18, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('ASK FIN AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
                ],
              ),
              SizedBox(height: 12),
              Text(
                '“Click here to ask your friend Fin about your spending patterns! 🤖”',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
