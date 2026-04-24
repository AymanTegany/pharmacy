import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_customers_usecase.dart';
import '../../domain/usecases/add_customer_usecase.dart';
import '../../domain/usecases/update_customer_usecase.dart';
import '../../domain/entities/customer_entity.dart';
import 'customer_state.dart';

class CustomerCubit extends Cubit<CustomerState> {
  final GetCustomersUseCase getCustomersUseCase;
  final AddCustomerUseCase addCustomerUseCase;
  final UpdateCustomerUseCase updateCustomerUseCase;

  CustomerCubit({
    required this.getCustomersUseCase,
    required this.addCustomerUseCase,
    required this.updateCustomerUseCase,
  }) : super(CustomerInitial());

  List<CustomerEntity> _allCustomers = [];

  Future<void> loadCustomers() async {
    emit(CustomerLoading());
    try {
      _allCustomers = await getCustomersUseCase();
      emit(CustomerLoaded(List.from(_allCustomers)));
    } catch (e) {
      emit(CustomerError(e.toString()));
    }
  }

  Future<void> addCustomer(CustomerEntity customer) async {
    try {
      await addCustomerUseCase(customer);
      await loadCustomers();
    } catch (e) {
      emit(CustomerError(e.toString()));
    }
  }

  Future<void> updateCustomer(CustomerEntity customer) async {
    try {
      await updateCustomerUseCase(customer);
      await loadCustomers();
    } catch (e) {
      emit(CustomerError(e.toString()));
    }
  }
}
