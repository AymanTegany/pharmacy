import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/medicine_entity.dart';
import '../cubit/medicine_cubit.dart';

class AddEditMedicinePage extends StatefulWidget {
  final MedicineEntity? medicine;

  const AddEditMedicinePage({super.key, this.medicine});

  @override
  State<AddEditMedicinePage> createState() => _AddEditMedicinePageState();
}

class _AddEditMedicinePageState extends State<AddEditMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _barcodeController;
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  DateTime? _selectedExpiryDate;

  @override
  void initState() {
    super.initState();
    _barcodeController = TextEditingController(text: widget.medicine?.barcode ?? '');
    _nameController = TextEditingController(text: widget.medicine?.name ?? '');
    _priceController = TextEditingController(text: widget.medicine?.price.toString() ?? '');
    _quantityController = TextEditingController(text: widget.medicine?.quantity.toString() ?? '');
    _selectedExpiryDate = widget.medicine?.expiryDate;
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  void _saveMedicine() {
    if (_formKey.currentState!.validate()) {
      final isEditing = widget.medicine != null;
      
      final medicine = MedicineEntity(
        id: isEditing ? widget.medicine!.id : const Uuid().v4(),
        barcode: _barcodeController.text.trim(),
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        quantity: int.parse(_quantityController.text),
        expiryDate: _selectedExpiryDate,
      );

      if (isEditing) {
        context.read<MedicineCubit>().updateMedicine(medicine);
      } else {
        context.read<MedicineCubit>().addMedicine(medicine);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.medicine != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل الدواء' : 'إضافة دواء جديد'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'تعديل بيانات الدواء' : 'بيانات الدواء الجديد',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _barcodeController,
                          decoration: const InputDecoration(labelText: 'رقم الدواء / الباركود (اختياري)', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'اسم الدواء', border: OutlineInputBorder()),
                          validator: (value) => value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _priceController,
                          decoration: const InputDecoration(labelText: 'السعر', border: OutlineInputBorder()),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
                            if (double.tryParse(value) == null) return 'يجب أن يكون رقماً صحيحاً';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(labelText: 'الكمية', border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
                            if (int.tryParse(value) == null) return 'يجب أن يكون رقماً صحيحاً';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selectedExpiryDate == null 
                                  ? 'تاريخ الصلاحية (اختياري)' 
                                  : 'تاريخ الصلاحية: ${DateFormat('yyyy-MM-dd').format(_selectedExpiryDate!)}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(Icons.calendar_today),
                              label: const Text('اختيار التاريخ'),
                            ),
                            if (_selectedExpiryDate != null)
                              IconButton(
                                icon: const Icon(Icons.clear, color: Colors.red),
                                onPressed: () => setState(() => _selectedExpiryDate = null),
                              )
                          ],
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saveMedicine,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(isEditing ? 'تحديث البيانات' : 'حفظ الدواء', style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
