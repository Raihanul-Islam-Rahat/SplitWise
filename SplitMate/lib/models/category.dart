class ExpenseCategory {
  final String name;
  final String icon;
  final int color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });

  static const List<ExpenseCategory> categories = [
    ExpenseCategory(name: 'Food', icon: '🍔', color: 0xFFFF4757),
    ExpenseCategory(name: 'Transport', icon: '🚗', color: 0xFF3742FA),
    ExpenseCategory(name: 'Accommodation', icon: '🏨', color: 0xFF2ED573),
    ExpenseCategory(name: 'Activities', icon: '🎉', color: 0xFFA55EEA),
    ExpenseCategory(name: 'Shopping', icon: '🛍️', color: 0xFFFFA502),
    ExpenseCategory(name: 'Other', icon: '💡', color: 0xFFDFE4EA),
  ];

  static ExpenseCategory? findByName(String name) {
    try {
      return categories.firstWhere((c) => c.name == name);
    } catch (e) {
      return categories.last; // Default to 'Other'
    }
  }
}