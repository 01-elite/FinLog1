import 'package:flutter/material.dart';
import '../models/transaction.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> _transactions = [
    Transaction(
      id: 't1',
      title: 'Groceries',
      amount: 50.0,
      date: DateTime.now(),
      category: 'Food',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FinLog'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.builder(
        itemCount: _transactions.length,
        itemBuilder: (ctx, index) {
          final tx = _transactions[index];
          return ListTile(
            leading: CircleAvatar(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FittedBox(
                  child: Text('\$${tx.amount}'),
                ),
              ),
            ),
            title: Text(tx.title),
            subtitle: Text(tx.date.toString()),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // We'll add logic to add transactions later
        child: const Icon(Icons.add),
      ),
    );
  }
}
