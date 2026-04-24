import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/add_transaction_usecase.dart';
import '../../domain/usecases/update_customer_usecase.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/customer_entity.dart';
import 'customer_statement_state.dart';
import 'package:uuid/uuid.dart';

class CustomerStatementCubit extends Cubit<CustomerStatementState> {
  final GetTransactionsUseCase getTransactionsUseCase;
  final AddTransactionUseCase addTransactionUseCase;
  final UpdateCustomerUseCase updateCustomerUseCase;

  CustomerStatementCubit({
    required this.getTransactionsUseCase,
    required this.addTransactionUseCase,
    required this.updateCustomerUseCase,
  }) : super(CustomerStatementInitial());

  Future<void> loadStatement(CustomerEntity customer) async {
    emit(CustomerStatementLoading());
    try {
      final transactions = await getTransactionsUseCase(customer.id);
      transactions.sort((a, b) => b.date.compareTo(a.date)); // Newest first
      emit(CustomerStatementLoaded(transactions, customer));
    } catch (e) {
      emit(CustomerStatementError(e.toString()));
    }
  }

  Future<void> addPayment(CustomerEntity customer, double amount) async {
    if (state is CustomerStatementLoaded) {
      try {
        final payment = TransactionEntity(
          id: const Uuid().v4(),
          customerId: customer.id,
          amount: amount,
          type: 'payment',
          date: DateTime.now(),
          description: 'دفعة سداد نقدية',
        );
        await addTransactionUseCase(payment);
        
        final updatedCustomer = customer.copyWith(balance: customer.balance - amount);
        await updateCustomerUseCase(updatedCustomer);
        
        await loadStatement(updatedCustomer);
      } catch (e) {
        emit(CustomerStatementError(e.toString()));
      }
    }
  }
}
