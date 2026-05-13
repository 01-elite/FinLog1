import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/split.dart';
import 'package:uuid/uuid.dart';

final splitProvider = StateNotifierProvider<SplitNotifier, List<FinLogSplit>>((ref) {
  return SplitNotifier();
});

class SplitNotifier extends StateNotifier<List<FinLogSplit>> {
  SplitNotifier() : super([
    // Sample Data
    FinLogSplit(
      id: '1',
      title: 'Dinner at Pizza Hut',
      totalAmount: 1200,
      paidBy: 'You',
      date: DateTime.now().subtract(const Duration(days: 1)),
      participants: [
        SplitParticipant(name: 'You', amount: 400),
        SplitParticipant(name: 'Rohit', amount: 400),
        SplitParticipant(name: 'Sneha', amount: 400),
      ],
    ),
    FinLogSplit(
      id: '2',
      title: 'Uber to Airport',
      totalAmount: 600,
      paidBy: 'Rohit',
      date: DateTime.now().subtract(const Duration(hours: 5)),
      participants: [
        SplitParticipant(name: 'You', amount: 300),
        SplitParticipant(name: 'Rohit', amount: 300),
      ],
    ),
  ]);

  void addSplit(String title, double totalAmount, String paidBy, List<SplitParticipant> participants) {
    final newSplit = FinLogSplit(
      id: const Uuid().v4(),
      title: title,
      totalAmount: totalAmount,
      paidBy: paidBy,
      participants: participants,
      date: DateTime.now(),
    );
    state = [newSplit, ...state];
  }
}
