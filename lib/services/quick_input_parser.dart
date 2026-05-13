class ParsedExpense {
  final double amount;
  final String description;
  final String category;

  ParsedExpense({required this.amount, required this.description, required this.category});
}

class QuickInputParser {
  static ParsedExpense parse(String input) {
    // Simple logic: Extract first number found
    final RegExp amountRegex = RegExp(r'(\d+)');
    final match = amountRegex.firstMatch(input);
    
    double amount = 0;
    if (match != null) {
      amount = double.tryParse(match.group(0)!) ?? 0;
    }

    // Remaining text is description
    String description = input.replaceAll(amountRegex, '').trim();
    if (description.isEmpty) description = 'Expense';

    // Simple category mapping
    String category = 'Other';
    String descLower = description.toLowerCase();
    
    if (descLower.contains('food') || descLower.contains('chach') || descLower.contains('dinner') || descLower.contains('lunch')) {
      category = 'Food';
    } else if (descLower.contains('uber') || descLower.contains('auto') || descLower.contains('petrol') || descLower.contains('travel')) {
      category = 'Travel';
    } else if (descLower.contains('shopping') || descLower.contains('amazon')) {
      category = 'Shopping';
    }

    return ParsedExpense(amount: amount, description: description, category: category);
  }
}
