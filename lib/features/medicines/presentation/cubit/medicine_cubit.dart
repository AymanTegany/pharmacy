import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/add_medicine_usecase.dart';
import '../../domain/usecases/get_medicines_usecase.dart';
import '../../domain/usecases/update_medicine_usecase.dart';
import '../../domain/usecases/delete_medicine_usecase.dart';
import '../../domain/entities/medicine_entity.dart';
import 'medicine_state.dart';

class MedicineCubit extends Cubit<MedicineState> {
  final GetMedicinesUseCase getMedicinesUseCase;
  final AddMedicineUseCase addMedicineUseCase;
  final UpdateMedicineUseCase updateMedicineUseCase;
  final DeleteMedicineUseCase deleteMedicineUseCase;

  List<MedicineEntity> _allMedicines = [];

  MedicineCubit({
    required this.getMedicinesUseCase,
    required this.addMedicineUseCase,
    required this.updateMedicineUseCase,
    required this.deleteMedicineUseCase,
  }) : super(MedicineInitial());

  Future<void> loadMedicines() async {
    emit(MedicineLoading());
    try {
      _allMedicines = await getMedicinesUseCase();
      emit(MedicineLoaded(List.from(_allMedicines)));
    } catch (e) {
      emit(MedicineError(e.toString()));
    }
  }

  Future<void> addMedicine(MedicineEntity medicine) async {
    emit(MedicineLoading());
    try {
      await addMedicineUseCase(medicine);
      await loadMedicines();
    } catch (e) {
      emit(MedicineError(e.toString()));
    }
  }

  Future<void> updateMedicine(MedicineEntity medicine) async {
    emit(MedicineLoading());
    try {
      await updateMedicineUseCase(medicine);
      await loadMedicines();
    } catch (e) {
      emit(MedicineError(e.toString()));
    }
  }

  Future<void> deleteMedicine(String id) async {
    emit(MedicineLoading());
    try {
      await deleteMedicineUseCase(id);
      await loadMedicines();
    } catch (e) {
      emit(MedicineError(e.toString()));
    }
  }

  void searchMedicines(String query) {
    if (state is MedicineLoaded || state is MedicineLoading) {
      if (query.isEmpty) {
        emit(MedicineLoaded(List.from(_allMedicines)));
      } else {
        final filtered = _allMedicines
            .where((m) => m.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        emit(MedicineLoaded(filtered));
      }
    }
  }
}
