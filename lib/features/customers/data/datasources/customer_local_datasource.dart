import '../models/customer_model.dart';
import 'package:hive/hive.dart';

abstract class CustomerLocalDataSource {
  Future<List<CustomerModel>> getCustomers();
  Future<void> addCustomer(CustomerModel customer);
  Future<void> updateCustomer(CustomerModel customer);
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  final Box<CustomerModel> box;

  CustomerLocalDataSourceImpl(this.box);

  @override
  Future<List<CustomerModel>> getCustomers() async {
    return box.values.toList();
  }

  @override
  Future<void> addCustomer(CustomerModel customer) async {
    await box.put(customer.id, customer);
  }

  @override
  Future<void> updateCustomer(CustomerModel customer) async {
    await box.put(customer.id, customer);
  }
}
