import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item_entity.dart';

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {}

class CartUpdated extends CartState {
  final List<CartItemEntity> items;
  final double total;

  const CartUpdated({required this.items, required this.total});

  @override
  List<Object> get props => [items, total];
}

class CartCheckoutSuccess extends CartState {}

class CartError extends CartState {
  final String message;
  const CartError(this.message);

  @override
  List<Object> get props => [message];
}
