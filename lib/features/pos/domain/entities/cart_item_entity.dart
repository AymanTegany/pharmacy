import 'package:equatable/equatable.dart';
import '../../../medicines/domain/entities/medicine_entity.dart';

class CartItemEntity extends Equatable {
  final MedicineEntity medicine;
  final int quantity;

  const CartItemEntity({
    required this.medicine,
    required this.quantity,
  });

  CartItemEntity copyWith({
    MedicineEntity? medicine,
    int? quantity,
  }) {
    return CartItemEntity(
      medicine: medicine ?? this.medicine,
      quantity: quantity ?? this.quantity,
    );
  }

  double get totalPrice => medicine.price * quantity;

  @override
  List<Object?> get props => [medicine, quantity];
}
