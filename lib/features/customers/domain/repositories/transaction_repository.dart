import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactions(String customerId);
  Future<void> addTransaction(TransactionEntity transaction);
}
