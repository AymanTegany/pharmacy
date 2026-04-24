import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<List<TransactionEntity>> getTransactions(String customerId) async {
    return await localDataSource.getTransactions(customerId);
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    await localDataSource.addTransaction(TransactionModel.fromEntity(transaction));
  }
}
