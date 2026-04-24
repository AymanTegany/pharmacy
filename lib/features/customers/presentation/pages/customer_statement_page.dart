import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/customer_entity.dart';
import '../cubit/customer_statement_cubit.dart';
import '../cubit/customer_statement_state.dart';
import '../cubit/customer_cubit.dart';

class CustomerStatementPage extends StatefulWidget {
  final CustomerEntity customer;

  const CustomerStatementPage({super.key, required this.customer});

  @override
  State<CustomerStatementPage> createState() => _CustomerStatementPageState();
}

class _CustomerStatementPageState extends State<CustomerStatementPage> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerStatementCubit>().loadStatement(widget.customer);
  }

  void _showAddPaymentDialog(CustomerEntity currentCustomer) {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة دفعة سداد نقدية'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: amountController,
            decoration: const InputDecoration(labelText: 'المبلغ المدفوع'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.isEmpty) return 'مطلوب';
              if (double.tryParse(v) == null || double.parse(v) <= 0) return 'قيمة غير صالحة';
              return null;
            },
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
                final amount = double.parse(amountController.text);
                context.read<CustomerStatementCubit>().addPayment(currentCustomer, amount);
                // Also refresh customers list in background
                context.read<CustomerCubit>().loadCustomers();
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ الدفعة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('كشف حساب: ${widget.customer.name}'),
      ),
      body: BlocBuilder<CustomerStatementCubit, CustomerStatementState>(
        builder: (context, state) {
          if (state is CustomerStatementLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CustomerStatementLoaded) {
            final c = state.customer;
            final balanceText = c.balance > 0 
                ? 'عليه \$${c.balance.toStringAsFixed(2)}' 
                : (c.balance < 0 ? 'له \$${(-c.balance).toStringAsFixed(2)}' : '0.00');
            final balanceColor = c.balance > 0 ? Colors.red : (c.balance < 0 ? Colors.green : Colors.black);

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  color: Colors.white,
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('إجمالي المديونية الحالية:', style: TextStyle(fontSize: 18)),
                          Text(balanceText, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: balanceColor)),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showAddPaymentDialog(c),
                        icon: const Icon(Icons.payments),
                        label: const Text('تسديد دفعة', style: TextStyle(fontSize: 18)),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Material(
                      elevation: 2,
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.teal.shade50),
                        columns: const [
                          DataColumn(label: Text('التاريخ', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('نوع الحركة', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('البيان', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: state.transactions.map((t) {
                          final isInvoice = t.type == 'invoice';
                          return DataRow(cells: [
                            DataCell(Text(DateFormat('yyyy-MM-dd hh:mm a').format(t.date))),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isInvoice ? Colors.red.shade100 : Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isInvoice ? 'مشتريات آجل' : 'سداد دفعة',
                                  style: TextStyle(color: isInvoice ? Colors.red : Colors.green, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataCell(Text(t.description)),
                            DataCell(Text(
                              '\$${t.amount.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else if (state is CustomerStatementError) {
            return Center(child: Text('خطأ: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
