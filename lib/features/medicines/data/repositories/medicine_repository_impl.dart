import '../../domain/entities/medicine_entity.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../datasources/medicine_local_datasource.dart';
import '../models/medicine_model.dart';

class MedicineRepositoryImpl implements MedicineRepository {
  final MedicineLocalDataSource localDataSource;

  MedicineRepositoryImpl(this.localDataSource);

  @override
  Future<void> addMedicine(MedicineEntity medicine) async {
    final model = MedicineModel.fromEntity(medicine);
    await localDataSource.addMedicine(model);
  }

  @override
  Future<void> updateMedicine(MedicineEntity medicine) async {
    final model = MedicineModel.fromEntity(medicine);
    await localDataSource.updateMedicine(model);
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await localDataSource.deleteMedicine(id);
  }

  @override
  Future<List<MedicineEntity>> getMedicines() async {
    return await localDataSource.getMedicines();
  }
}
