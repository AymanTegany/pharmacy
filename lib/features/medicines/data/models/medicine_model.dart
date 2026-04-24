import '../../domain/entities/medicine_entity.dart';
import 'package:hive/hive.dart';

class MedicineModel extends MedicineEntity {
  const MedicineModel({
    required super.id,
    super.barcode,
    required super.name,
    required super.price,
    required super.quantity,
    super.expiryDate,
  });

  factory MedicineModel.fromEntity(MedicineEntity entity) {
    return MedicineModel(
      id: entity.id,
      barcode: entity.barcode,
      name: entity.name,
      price: entity.price,
      quantity: entity.quantity,
      expiryDate: entity.expiryDate,
    );
  }
}

class MedicineModelAdapter extends TypeAdapter<MedicineModel> {
  @override
  final int typeId = 0;

  @override
  MedicineModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicineModel(
      id: fields[0] as String,
      name: fields[1] as String,
      price: fields[2] as double,
      quantity: fields[3] as int,
      expiryDate: fields.containsKey(4) ? fields[4] as DateTime? : null,
      barcode: fields.containsKey(5) ? fields[5] as String : '',
    );
  }

  @override
  void write(BinaryWriter writer, MedicineModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.expiryDate)
      ..writeByte(5)
      ..write(obj.barcode);
  }
}
