import 'package:equatable/equatable.dart';
import 'cart_item_entity.dart';

class OrderEntity extends Equatable {
  final String id;
  final List<CartItemEntity> items;
  final double totalAmount;
  final DateTime date;
  final String? customerId;

  const OrderEntity({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.date,
    this.customerId,
  });

  @override
  List<Object?> get props => [id, items, totalAmount, date, customerId];
}
