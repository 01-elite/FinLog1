class SplitParticipant {
  final String name;
  final double amount;

  SplitParticipant({required this.name, required this.amount});

  Map<String, dynamic> toMap() => {
    'name': name,
    'amount': amount,
  };

  factory SplitParticipant.fromMap(Map<String, dynamic> map) => SplitParticipant(
    name: map['name'],
    amount: map['amount'],
  );
}

class FinLogSplit {
  final String id;
  final String title;
  final double totalAmount;
  final String paidBy; // Who paid the full amount
  final List<SplitParticipant> participants; // Who is involved and how much they owe/share
  final DateTime date;
  final bool isSettled;

  FinLogSplit({
    required this.id,
    required this.title,
    required this.totalAmount,
    required this.paidBy,
    required this.participants,
    required this.date,
    this.isSettled = false,
  });

  // Helper to determine if current user (You) is owed or owes
  String getOwedStatus() {
    if (paidBy == 'You') {
      double totalOwedToYou = participants
          .where((p) => p.name != 'You')
          .fold(0, (sum, p) => sum + p.amount);
      return totalOwedToYou > 0 ? 'You receive ₹${totalOwedToYou.toStringAsFixed(0)}' : 'Settled';
    } else {
      final yourPart = participants.firstWhere((p) => p.name == 'You', orElse: () => SplitParticipant(name: 'You', amount: 0));
      return 'You owe ₹${yourPart.amount.toStringAsFixed(0)} to $paidBy';
    }
  }
}
