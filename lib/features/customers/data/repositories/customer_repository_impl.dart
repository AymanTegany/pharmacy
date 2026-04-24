import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_local_datasource.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerLocalDataSource localDataSource;

  CustomerRepositoryImpl(this.localDataSource);

  @override
  Future<List<CustomerEntity>> getCustomers() async {
    return await localDataSource.getCustomers();
  }

  @override
  Future<void> addCustomer(CustomerEntity customer) async {
    await localDataSource.addCustomer(CustomerModel.fromEntity(customer));
  }

  @override
  Future<void> updateCustomer(CustomerEntity customer) async {
    await localDataSource.updateCustomer(CustomerModel.fromEntity(customer));
  }
}
