import 'package:equatable/equatable.dart';

class CustomerEntity extends Equatable {
  final String id;
  final String name;
  final String phone;
  final double balance; // Positive means customer owes pharmacy

  const CustomerEntity({
    required this.id,
    required this.name,
    this.phone = '',
    this.balance = 0.0,
  });

  CustomerEntity copyWith({
    String? id,
    String? name,
    String? phone,
    double? balance,
  }) {
    return CustomerEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      balance: balance ?? this.balance,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, balance];
}
