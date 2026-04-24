import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../cubit/customer_cubit.dart';
import '../cubit/customer_state.dart';
import '../../domain/entities/customer_entity.dart';
import 'customer_statement_page.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerCubit>().loadCustomers();
  }

  void _showAddEditDialog([CustomerEntity? customer]) {
    final nameController = TextEditingController(text: customer?.name ?? '');
    final phoneController = TextEditingController(text: customer?.phone ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(customer == null ? 'إضافة عميل جديد' : 'تعديل بيانات العميل'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'اسم العميل'),
                validator: (v) => v!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                if (customer == null) {
                  context.read<CustomerCubit>().addCustomer(CustomerEntity(
                    id: const Uuid().v4(),
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                  ));
                } else {
                  context.read<CustomerCubit>().updateCustomer(customer.copyWith(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                  ));
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة العملاء'),
      ),
      body: BlocBuilder<CustomerCubit, CustomerState>(
        builder: (context, state) {
          if (state is CustomerLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CustomerLoaded) {
            if (state.customers.isEmpty) {
              return const Center(child: Text('لا يوجد عملاء مضافين', style: TextStyle(fontSize: 18)));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(Colors.teal.shade50),
                  columns: const [
                    DataColumn(label: Text('الاسم', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('رقم الهاتف', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('الرصيد / المديونية', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('إجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: state.customers.map((c) {
                    final balanceText = c.balance > 0 
                        ? 'عليه \$${c.balance.toStringAsFixed(2)}' 
                        : (c.balance < 0 ? 'له \$${(-c.balance).toStringAsFixed(2)}' : '0.00');
                    final balanceColor = c.balance > 0 ? Colors.red : (c.balance < 0 ? Colors.green : Colors.black);

                    return DataRow(cells: [
                      DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(Text(c.phone.isEmpty ? 'لا يوجد' : c.phone)),
                      DataCell(Text(balanceText, style: TextStyle(color: balanceColor, fontWeight: FontWeight.bold))),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.receipt_long, color: Colors.teal),
                            tooltip: 'كشف حساب',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CustomerStatementPage(customer: c)),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            tooltip: 'تعديل',
                            onPressed: () => _showAddEditDialog(c),
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            );
          } else if (state is CustomerError) {
            return Center(child: Text('خطأ: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة عميل'),
      ),
    );
  }
}
