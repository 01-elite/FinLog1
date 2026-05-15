class Goal {
  final String title;
  final double targetAmount;
  final double savedAmount;

  Goal({
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'targetAmount': targetAmount,
    'savedAmount': savedAmount,
  };

  factory Goal.fromMap(Map<String, dynamic> map) => Goal(
    title: map['title'],
    targetAmount: map['targetAmount'],
    savedAmount: map['savedAmount'],
  );
}
