import 'package:hive/hive.dart';
import '../models/order_model.dart';

abstract class OrderLocalDataSource {
  Future<void> saveOrder(OrderModel order);
  Future<List<OrderModel>> getOrders();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final Box<OrderModel> box;

  OrderLocalDataSourceImpl(this.box);

  @override
  Future<void> saveOrder(OrderModel order) async {
    await box.put(order.id, order);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    return box.values.toList();
  }
}
