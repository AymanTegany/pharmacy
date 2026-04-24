import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_datasource.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource localDataSource;

  OrderRepositoryImpl(this.localDataSource);

  @override
  Future<void> saveOrder(OrderEntity order) async {
    final model = OrderModel.fromEntity(order);
    await localDataSource.saveOrder(model);
  }

  @override
  Future<List<OrderEntity>> getOrders() async {
    return await localDataSource.getOrders();
  }
}
