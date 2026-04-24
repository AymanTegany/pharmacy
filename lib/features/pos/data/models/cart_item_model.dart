import 'package:hive/hive.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../../medicines/data/models/medicine_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.medicine,
    required super.quantity,
  });

  factory CartItemModel.fromEntity(CartItemEntity entity) {
    return CartItemModel(
      medicine: entity.medicine,
      quantity: entity.quantity,
    );
  }
}

class CartItemModelAdapter extends TypeAdapter<CartItemModel> {
  @override
  final int typeId = 1;

  @override
  CartItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CartItemModel(
      medicine: fields[0] as MedicineModel,
      quantity: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CartItemModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(MedicineModel.fromEntity(obj.medicine))
      ..writeByte(1)
      ..write(obj.quantity);
  }
}
