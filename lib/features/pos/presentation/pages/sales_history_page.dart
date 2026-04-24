import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/order_history_cubit.dart';
import '../cubit/order_history_state.dart';

class SalesHistoryPage extends StatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  State<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends State<SalesHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderHistoryCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل المبيعات والفواتير'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: BlocBuilder<OrderHistoryCubit, OrderHistoryState>(
        builder: (context, state) {
          if (state is OrderHistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is OrderHistoryLoaded) {
            if (state.orders.isEmpty) {
              return const Center(
                child: Text('لا توجد مبيعات سابقة.', style: TextStyle(fontSize: 18, color: Colors.grey)),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.orders.length,
              itemBuilder: (context, index) {
                final order = state.orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ExpansionTile(
                    title: Text(
                      'فاتورة #${order.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(DateFormat('yyyy-MM-dd hh:mm a').format(order.date)),
                    trailing: Text(
                      '\$${order.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal),
                    ),
                    children: [
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('تفاصيل الفاتورة', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 16)),
                            const SizedBox(height: 8),
                            Table(
                              columnWidths: const {
                                0: FlexColumnWidth(3),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(1),
                              },
                              border: TableBorder(bottom: BorderSide(color: Colors.grey.shade300)),
                              children: [
                                const TableRow(
                                  children: [
                                    Padding(padding: EdgeInsets.all(8.0), child: Text('الصنف', style: TextStyle(fontWeight: FontWeight.bold))),
                                    Padding(padding: EdgeInsets.all(8.0), child: Text('الكمية', style: TextStyle(fontWeight: FontWeight.bold))),
                                    Padding(padding: EdgeInsets.all(8.0), child: Text('المجموع', style: TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                ),
                                ...order.items.map((item) {
                                  return TableRow(
                                    children: [
                                      Padding(padding: const EdgeInsets.all(8.0), child: Text(item.medicine.name)),
                                      Padding(padding: const EdgeInsets.all(8.0), child: Text('${item.quantity}')),
                                      Padding(padding: const EdgeInsets.all(8.0), child: Text('\$${item.totalPrice.toStringAsFixed(2)}')),
                                    ],
                                  );
                                }),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          } else if (state is OrderHistoryError) {
            return Center(child: Text('خطأ: ${state.message}', style: const TextStyle(color: Colors.red)));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
