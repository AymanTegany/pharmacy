import '../../domain/entities/order_entity.dart';
import 'cart_item_model.dart';
import 'package:hive/hive.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.items,
    required super.totalAmount,
    required super.date,
    super.customerId,
  });

  factory OrderModel.fromEntity(OrderEntity entity) {
    return OrderModel(
      id: entity.id,
      items: entity.items.map((e) => CartItemModel.fromEntity(e)).toList(),
      totalAmount: entity.totalAmount,
      date: entity.date,
      customerId: entity.customerId,
    );
  }
}

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 2;

  @override
  OrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderModel(
      id: fields[0] as String,
      items: (fields[1] as List).cast<CartItemModel>(),
      totalAmount: fields[2] as double,
      date: fields[3] as DateTime,
      customerId: fields.containsKey(4) ? fields[4] as String? : null,
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.items)
      ..writeByte(2)
      ..write(obj.totalAmount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.customerId);
  }
}
