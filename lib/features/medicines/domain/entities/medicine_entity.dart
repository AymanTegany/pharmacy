import 'package:equatable/equatable.dart';

class MedicineEntity extends Equatable {
  final String id;
  final String barcode;
  final String name;
  final double price;
  final int quantity;
  final DateTime? expiryDate;

  const MedicineEntity({
    required this.id,
    this.barcode = '',
    required this.name,
    required this.price,
    required this.quantity,
    this.expiryDate,
  });

  @override
  List<Object?> get props => [id, barcode, name, price, quantity, expiryDate];

  MedicineEntity copyWith({
    String? id,
    String? barcode,
    String? name,
    double? price,
    int? quantity,
    DateTime? expiryDate,
  }) {
    return MedicineEntity(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}
