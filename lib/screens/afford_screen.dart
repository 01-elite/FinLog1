import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/expense_provider.dart';
import '../providers/goal_provider.dart';

class AffordScreen extends ConsumerStatefulWidget {
  const AffordScreen({super.key});

  @override
  ConsumerState<AffordScreen> createState() => _AffordScreenState();
}

class _AffordScreenState extends ConsumerState<AffordScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _goalTitleController = TextEditingController();
  final TextEditingController _goalAmountController = TextEditingController();
  String? _resultMessage;
  bool? _canAfford;

  void _checkAffordability() {
    final inputAmount = double.tryParse(_controller.text) ?? 0;
    if (inputAmount <= 0) return;

    final expenses = ref.read(expenseProvider);
    final now = DateTime.now();
    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);

    const monthlyBudget = 10000.0; 
    final remainingBudget = monthlyBudget - totalSpentThisMonth;

    setState(() {
      if (inputAmount > remainingBudget) {
        _canAfford = false;
        _resultMessage = "Nope. You only have ₹${remainingBudget.toStringAsFixed(0)} left in your budget 😶.";
      } else {
        _canAfford = true;
        _resultMessage = "Go for it! ₹${inputAmount.toStringAsFixed(0)} won't hurt your wallet today 👍.";
      }
    });
  }

  void _showSetGoalDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set a Saving Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _goalTitleController,
              decoration: const InputDecoration(hintText: 'What are you saving for? (e.g. iPhone)'),
            ),
            TextField(
              controller: _goalAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Target Amount'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final title = _goalTitleController.text;
              final amount = double.tryParse(_goalAmountController.text) ?? 0;
              if (title.isNotEmpty && amount > 0) {
                ref.read(goalProvider.notifier).setGoal(title, amount);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Goal set successfully! 🎯')),
                );
              }
            },
            child: const Text('Set Goal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Can I Afford This?', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: _showSetGoalDialog,
            icon: const Icon(Icons.track_changes, color: Color(0xFFFFD60A)),
            tooltip: 'Set a Goal',
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              "Planning a purchase or want to save up? FinLog is here to help.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '₹0', border: InputBorder.none),
              onChanged: (_) => setState(() => _resultMessage = null),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _checkAffordability,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD60A),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Check Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            if (_resultMessage != null) ...[
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _canAfford == true ? const Color(0xFFF0FFF4) : const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _canAfford == true ? Colors.green.shade200 : Colors.red.shade200),
                ),
                child: Text(_resultMessage!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              ),
            ],
            const SizedBox(height: 40),
            OutlinedButton.icon(
              onPressed: _showSetGoalDialog,
              icon: const Icon(Icons.add_task),
              label: const Text('Set a New Saving Goal'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
