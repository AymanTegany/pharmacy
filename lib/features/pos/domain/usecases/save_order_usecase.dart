import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class SaveOrderUseCase {
  final OrderRepository repository;

  SaveOrderUseCase(this.repository);

  Future<void> call(OrderEntity order) async {
    return await repository.saveOrder(order);
  }
}
