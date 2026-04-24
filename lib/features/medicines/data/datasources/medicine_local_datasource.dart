import '../models/medicine_model.dart';
import 'package:hive/hive.dart';

abstract class MedicineLocalDataSource {
  Future<List<MedicineModel>> getMedicines();
  Future<void> addMedicine(MedicineModel medicine);
  Future<void> updateMedicine(MedicineModel medicine);
  Future<void> deleteMedicine(String id);
}

class MedicineLocalDataSourceImpl implements MedicineLocalDataSource {
  final Box<MedicineModel> box;

  MedicineLocalDataSourceImpl(this.box);

  @override
  Future<List<MedicineModel>> getMedicines() async {
    return box.values.toList();
  }

  @override
  Future<void> addMedicine(MedicineModel medicine) async {
    await box.put(medicine.id, medicine);
  }

  @override
  Future<void> updateMedicine(MedicineModel medicine) async {
    await box.put(medicine.id, medicine);
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await box.delete(id);
  }
}
