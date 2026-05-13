import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/expense_provider.dart';

class AffordScreen extends ConsumerStatefulWidget {
  const AffordScreen({super.key});

  @override
  ConsumerState<AffordScreen> createState() => _AffordScreenState();
}

class _AffordScreenState extends ConsumerState<AffordScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _resultMessage;
  bool? _canAfford;
  double _spendingVelocity = 0.0;

  void _checkAffordability() {
    final inputAmount = double.tryParse(_controller.text) ?? 0;
    if (inputAmount <= 0) return;

    final expenses = ref.read(expenseProvider);
    final now = DateTime.now();
    
    // 1. Calculate Monthly Spending
    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);

    // 2. Set Budget (We can make this dynamic later)
    const monthlyBudget = 10000.0; 
    final remainingBudget = monthlyBudget - totalSpentThisMonth;

    // 3. Simple AI-like Logic (Spending Velocity)
    final daysPassed = now.day;
    _spendingVelocity = totalSpentThisMonth / daysPassed;
    final projectedMonthlySpend = _spendingVelocity * 30;

    setState(() {
      if (inputAmount > remainingBudget) {
        _canAfford = false;
        _resultMessage = "Nope. You only have ₹${remainingBudget.toStringAsFixed(0)} left in your budget 😶.";
      } else if (projectedMonthlySpend + inputAmount > monthlyBudget) {
        _canAfford = true; // Technically yes, but warning
        _resultMessage = "You can, but you're spending too fast this month! You might go broke by the 25th 😬.";
      } else {
        _canAfford = true;
        _resultMessage = "Go for it! ₹${inputAmount.toStringAsFixed(0)} won't hurt your wallet today 👍.";
      }
    });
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "FinLog checks your budget and spending speed to give you an honest answer.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 60),
            
            // Large Amount Input
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, letterSpacing: -2),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: '₹0',
                hintStyle: TextStyle(color: Color(0xFFE0E0E0)),
                border: InputBorder.none,
              ),
              onChanged: (_) => setState(() => _resultMessage = null),
            ),
            
            const SizedBox(height: 60),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _checkAffordability,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD60A),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Ask FinLog', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),

            if (_resultMessage != null) ...[
              const SizedBox(height: 40),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _canAfford == true ? const Color(0xFFF0FFF4) : const Color(0xFFFFF5F5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _canAfford == true ? Colors.green.shade200 : Colors.red.shade200,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _canAfford == true ? Icons.check_circle_outline : Icons.error_outline,
                      color: _canAfford == true ? Colors.green : Colors.red,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _resultMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: _canAfford == true ? Colors.green.shade900 : Colors.red.shade900,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
