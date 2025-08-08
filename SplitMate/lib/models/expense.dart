import 'package:uuid/uuid.dart';

class Payer {
  final String id;
  final double amount;

  Payer({
    required this.id,
    required this.amount,
  });

  factory Payer.fromJson(Map<String, dynamic> json) {
    return Payer(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
    };
  }
}

class Expense {
  final String id;
  final String description;
  final double amount;
  final String category;
  final bool isPersonal;
  final bool paidByGroupEqually;
  final List<Payer> payers;
  final List<String> participantIds;
  final DateTime timestamp;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.isPersonal,
    required this.paidByGroupEqually,
    required this.payers,
    required this.participantIds,
    required this.timestamp,
  });

  factory Expense.create({
    required String description,
    required double amount,
    required String category,
    required bool isPersonal,
    required bool paidByGroupEqually,
    required List<Payer> payers,
    required List<String> participantIds,
  }) {
    return Expense(
      id: const Uuid().v4(),
      description: description,
      amount: amount,
      category: category,
      isPersonal: isPersonal,
      paidByGroupEqually: paidByGroupEqually,
      payers: payers,
      participantIds: participantIds,
      timestamp: DateTime.now(),
    );
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      isPersonal: json['isPersonal'] as bool,
      paidByGroupEqually: json['paidByGroupEqually'] as bool,
      payers: (json['payers'] as List)
          .map((p) => Payer.fromJson(p as Map<String, dynamic>))
          .toList(),
      participantIds: (json['participantIds'] as List)
          .map((id) => id as String)
          .toList(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'category': category,
      'isPersonal': isPersonal,
      'paidByGroupEqually': paidByGroupEqually,
      'payers': payers.map((p) => p.toJson()).toList(),
      'participantIds': participantIds,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}