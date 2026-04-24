import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<void> saveOrder(OrderEntity order);
  Future<List<OrderEntity>> getOrders();
}
