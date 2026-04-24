import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final String customerId;
  final double amount;
  final String type; // 'invoice', 'payment'
  final DateTime date;
  final String description;

  const TransactionEntity({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.type,
    required this.date,
    this.description = '',
  });

  @override
  List<Object?> get props => [id, customerId, amount, type, date, description];
}
