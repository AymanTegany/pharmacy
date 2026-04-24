import '../../domain/entities/transaction_entity.dart';
import 'package:hive/hive.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.customerId,
    required super.amount,
    required super.type,
    required super.date,
    super.description,
  });

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      customerId: entity.customerId,
      amount: entity.amount,
      type: entity.type,
      date: entity.date,
      description: entity.description,
    );
  }
}

class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 4;

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionModel(
      id: fields[0] as String,
      customerId: fields[1] as String,
      amount: fields[2] as double,
      type: fields[3] as String,
      date: fields[4] as DateTime,
      description: fields[5] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.description);
  }
}
