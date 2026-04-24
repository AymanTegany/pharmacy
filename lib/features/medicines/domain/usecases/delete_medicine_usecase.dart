import '../repositories/medicine_repository.dart';

class DeleteMedicineUseCase {
  final MedicineRepository repository;

  DeleteMedicineUseCase(this.repository);

  Future<void> call(String id) async {
    return await repository.deleteMedicine(id);
  }
}
