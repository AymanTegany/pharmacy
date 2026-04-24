import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/customer_entity.dart';

abstract class CustomerStatementState extends Equatable {
  const CustomerStatementState();

  @override
  List<Object> get props => [];
}

class CustomerStatementInitial extends CustomerStatementState {}

class CustomerStatementLoading extends CustomerStatementState {}

class CustomerStatementLoaded extends CustomerStatementState {
  final List<TransactionEntity> transactions;
  final CustomerEntity customer;

  const CustomerStatementLoaded(this.transactions, this.customer);

  @override
  List<Object> get props => [transactions, customer];
}

class CustomerStatementError extends CustomerStatementState {
  final String message;

  const CustomerStatementError(this.message);

  @override
  List<Object> get props => [message];
}
