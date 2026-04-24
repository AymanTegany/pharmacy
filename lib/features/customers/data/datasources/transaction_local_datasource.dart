import '../models/transaction_model.dart';
import 'package:hive/hive.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions(String customerId);
  Future<void> addTransaction(TransactionModel transaction);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Box<TransactionModel> box;

  TransactionLocalDataSourceImpl(this.box);

  @override
  Future<List<TransactionModel>> getTransactions(String customerId) async {
    return box.values.where((t) => t.customerId == customerId).toList();
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    await box.put(transaction.id, transaction);
  }
}
