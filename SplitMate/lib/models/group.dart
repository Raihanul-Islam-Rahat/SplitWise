import 'package:uuid/uuid.dart';
import 'member.dart';
import 'expense.dart';

class Group {
  final String id;
  final String name;
  final double budget;
  final bool deleted;
  final bool completed;
  final List<Member> members;
  final List<Expense> expenses;
  final DateTime? deletedAt;

  Group({
    required this.id,
    required this.name,
    required this.budget,
    required this.deleted,
    required this.completed,
    required this.members,
    required this.expenses,
    this.deletedAt,
  });

  factory Group.create({
    required String name,
    required String currentUserId,
  }) {
    return Group(
      id: const Uuid().v4(),
      name: name,
      budget: 0.0,
      deleted: false,
      completed: false,
      members: [Member(id: currentUserId, name: 'You')],
      expenses: [],
    );
  }

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String,
      name: json['name'] as String,
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      deleted: json['deleted'] as bool? ?? false,
      completed: json['completed'] as bool? ?? false,
      members: (json['members'] as List?)
              ?.map((m) => Member.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      expenses: (json['expenses'] as List?)
              ?.map((e) => Expense.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'budget': budget,
      'deleted': deleted,
      'completed': completed,
      'members': members.map((m) => m.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  Group copyWith({
    String? name,
    double? budget,
    bool? deleted,
    bool? completed,
    List<Member>? members,
    List<Expense>? expenses,
    DateTime? deletedAt,
  }) {
    return Group(
      id: id,
      name: name ?? this.name,
      budget: budget ?? this.budget,
      deleted: deleted ?? this.deleted,
      completed: completed ?? this.completed,
      members: members ?? this.members,
      expenses: expenses ?? this.expenses,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  // Calculate member balances
  Map<String, double> getBalances() {
    final balances = <String, double>{};
    
    // Initialize all member balances to 0
    for (final member in members) {
      balances[member.id] = 0.0;
    }

    // Process expenses
    for (final expense in expenses) {
      if (expense.isPersonal) continue;

      // Add amounts paid by each member
      for (final payer in expense.payers) {
        balances[payer.id] = (balances[payer.id] ?? 0) + payer.amount;
      }

      // Subtract equal share from each participant
      if (expense.participantIds.isNotEmpty) {
        final sharePerPerson = expense.amount / expense.participantIds.length;
        for (final participantId in expense.participantIds) {
          balances[participantId] = 
              (balances[participantId] ?? 0) - sharePerPerson;
        }
      }
    }

    return balances;
  }

  double get totalGroupSpending {
    return expenses
        .where((e) => e.paidByGroupEqually && !e.isPersonal)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get remainingBudget => budget - totalGroupSpending;

  double getTotalPaidByUser(String userId) {
    return expenses.fold(0.0, (sum, expense) {
      final userPaid = expense.payers
          .where((p) => p.id == userId)
          .fold(0.0, (payerSum, payer) => payerSum + payer.amount);
      return sum + userPaid;
    });
  }

  Map<String, double> getExpensesByCategory() {
    final categoryTotals = <String, double>{};
    
    for (final expense in expenses) {
      if (!expense.isPersonal) {
        categoryTotals[expense.category] = 
            (categoryTotals[expense.category] ?? 0) + expense.amount;
      }
    }
    
    return categoryTotals;
  }
}