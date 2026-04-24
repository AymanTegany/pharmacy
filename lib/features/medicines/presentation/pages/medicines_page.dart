import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/medicine_cubit.dart';
import '../cubit/medicine_state.dart';
import 'add_edit_medicine_page.dart';

class MedicinesPage extends StatefulWidget {
  const MedicinesPage({super.key});

  @override
  State<MedicinesPage> createState() => _MedicinesPageState();
}

class _MedicinesPageState extends State<MedicinesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<MedicineCubit>().loadMedicines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف', style: TextStyle(color: Colors.red)),
        content: Text('هل أنت متأكد من حذف "$name"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<MedicineCubit>().deleteMedicine(id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Widget _buildStockBadge(int quantity) {
    if (quantity == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(20)),
        child: const Text('نفد تماماً', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      );
    } else if (quantity <= 5) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(20)),
        child: Text('منخفض: $quantity', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(20)),
        child: Text('متوفر: $quantity', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('المخزن / إدارة الأدوية'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'البحث عن طريق الباركود أو اسم الدواء...',
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<MedicineCubit>().searchMedicines('');
                  },
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.teal)),
              ),
              onChanged: (value) => context.read<MedicineCubit>().searchMedicines(value),
            ),
          ),
          Expanded(
            child: BlocBuilder<MedicineCubit, MedicineState>(
              builder: (context, state) {
                if (state is MedicineLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is MedicineLoaded) {
                  if (state.medicines.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          const Text('لا يوجد أدوية. قم بإضافة صنف جديد!', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    );
                  }
                  
                  return SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Material(
                          elevation: 2,
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(Colors.teal.shade50),
                            dataRowMaxHeight: 65,
                            columns: const [
                              DataColumn(label: Text('الباركود', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              DataColumn(label: Text('اسم الدواء', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              DataColumn(label: Text('السعر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              DataColumn(label: Text('حالة المخزون', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              DataColumn(label: Text('تاريخ الصلاحية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              DataColumn(label: Text('إجراءات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                            ],
                            rows: state.medicines.map((medicine) {
                              final isExpired = medicine.expiryDate != null && medicine.expiryDate!.isBefore(DateTime.now());
                              return DataRow(
                                cells: [
                                  DataCell(Text(medicine.barcode.isEmpty ? 'لا يوجد' : medicine.barcode)),
                                  DataCell(Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                  DataCell(Text('\$${medicine.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold))),
                                  DataCell(_buildStockBadge(medicine.quantity)),
                                  DataCell(Text(
                                    medicine.expiryDate != null ? DateFormat('yyyy-MM-dd').format(medicine.expiryDate!) : 'غير محدد',
                                    style: TextStyle(color: isExpired ? Colors.red : Colors.black, fontWeight: isExpired ? FontWeight.bold : FontWeight.normal),
                                  )),
                                  DataCell(Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AddEditMedicinePage(medicine: medicine),
                                            ),
                                          );
                                        },
                                        tooltip: 'تعديل',
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _confirmDelete(context, medicine.id, medicine.name),
                                        tooltip: 'حذف',
                                      ),
                                    ],
                                  )),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  );
                } else if (state is MedicineError) {
                  return Center(child: Text('خطأ: ${state.message}'));
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditMedicinePage()),
          );
        },
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة دواء', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
