import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../medicines/presentation/cubit/medicine_cubit.dart';
import '../../../medicines/presentation/cubit/medicine_state.dart';
import '../../../medicines/presentation/pages/medicines_page.dart';
import '../../../customers/presentation/cubit/customer_cubit.dart';
import '../../../customers/presentation/cubit/customer_state.dart';
import '../../../customers/presentation/pages/customers_page.dart';
import '../../../customers/domain/entities/customer_entity.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'sales_history_page.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(text: '1');
  final TextEditingController _paidAmountController = TextEditingController();
  final FocusNode _barcodeFocus = FocusNode();

  CustomerEntity? _selectedCustomer;

  @override
  void initState() {
    super.initState();
    context.read<MedicineCubit>().loadMedicines();
    context.read<CustomerCubit>().loadCustomers();
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _quantityController.dispose();
    _paidAmountController.dispose();
    _barcodeFocus.dispose();
    super.dispose();
  }

  void _addToCart() {
    final barcode = _barcodeController.text.trim();
    final qtyText = _quantityController.text.trim();
    
    if (barcode.isEmpty) return;
    
    final qty = int.tryParse(qtyText) ?? 1;
    if (qty <= 0) return;

    final medicineState = context.read<MedicineCubit>().state;
    if (medicineState is MedicineLoaded) {
      final medicineMatches = medicineState.medicines.where(
        (m) => m.barcode.toLowerCase() == barcode.toLowerCase() || 
               m.name.toLowerCase() == barcode.toLowerCase() ||
               m.id == barcode
      ).toList();

      if (medicineMatches.isNotEmpty) {
        final medicine = medicineMatches.first;
        if (medicine.quantity < qty) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('الكمية لا تكفي! المتاح: ${medicine.quantity}'), backgroundColor: Colors.orange),
           );
           return;
        }

        for(int i=0; i<qty; i++) {
           context.read<CartCubit>().addToCart(medicine);
        }
        
        _barcodeController.clear();
        _quantityController.text = '1';
        _barcodeFocus.requestFocus();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الصنف غير موجود!'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _checkout(double totalAmount) {
    double paidAmount = totalAmount; // Default to full payment if no customer
    
    if (_selectedCustomer != null) {
      if (_paidAmountController.text.isNotEmpty) {
        paidAmount = double.tryParse(_paidAmountController.text) ?? 0.0;
      } else {
        paidAmount = 0.0; // If they select a customer and leave it empty, assume 0 paid (full debt)
      }
    }

    context.read<CartCubit>().checkout(
      customer: _selectedCustomer,
      paidAmount: paidAmount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نظام الكاشير (نقطة البيع)'),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomersPage()),
              );
            },
            icon: const Icon(Icons.people, color: Colors.teal),
            label: const Text('العملاء', style: TextStyle(color: Colors.teal)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SalesHistoryPage()),
              );
            },
            icon: const Icon(Icons.history, color: Colors.teal),
            label: const Text('سجل المبيعات', style: TextStyle(color: Colors.teal)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MedicinesPage()),
              );
            },
            icon: const Icon(Icons.inventory, color: Colors.teal),
            label: const Text('المخزن / الأدوية', style: TextStyle(color: Colors.teal)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: BlocListener<CartCubit, CartState>(
        listener: (context, state) {
           if (state is CartCheckoutSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ الفاتورة بنجاح!'), backgroundColor: Colors.green),
              );
              context.read<MedicineCubit>().loadMedicines();
              setState(() {
                _selectedCustomer = null;
                _paidAmountController.clear();
              });
           } else if (state is CartError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.red),
              );
           }
        },
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                color: Colors.grey.shade100,
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.point_of_sale, size: 100, color: Colors.teal),
                    const SizedBox(height: 32),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('إدخال بيانات الصنف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _barcodeController,
                              focusNode: _barcodeFocus,
                              decoration: InputDecoration(
                                labelText: 'رقم الدواء / الباركود / الاسم',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                prefixIcon: const Icon(Icons.qr_code_scanner),
                              ),
                              onSubmitted: (_) => _addToCart(),
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _quantityController,
                              decoration: InputDecoration(
                                labelText: 'الكمية',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                prefixIcon: const Icon(Icons.numbers),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              onSubmitted: (_) => _addToCart(),
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: ElevatedButton.icon(
                                onPressed: _addToCart,
                                icon: const Icon(Icons.add_shopping_cart),
                                label: const Text('إضافة للفاتورة', style: TextStyle(fontSize: 20)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(
              flex: 1,
              child: _buildCartSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSection() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal.shade50,
            width: double.infinity,
            child: const Text(
              'الفاتورة الحالية',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
          ),
          Expanded(
            child: BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                if (state is CartUpdated && state.items.isNotEmpty) {
                  return ListView.separated(
                    itemCount: state.items.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return ListTile(
                        title: Text(item.medicine.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('\$${item.medicine.price.toStringAsFixed(2)} x ${item.quantity} = \$${item.totalPrice.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => context.read<CartCubit>().updateQuantity(item.medicine.id, item.quantity + 1),
                            ),
                            Text('${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => context.read<CartCubit>().updateQuantity(item.medicine.id, item.quantity - 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<CartCubit>().removeFromCart(item.medicine.id),
                            )
                          ],
                        ),
                      );
                    },
                  );
                }
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('الفاتورة فارغة', style: TextStyle(color: Colors.grey, fontSize: 18)),
                    ],
                  ),
                );
              },
            ),
          ),
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              double total = 0;
              bool hasItems = false;
              if (state is CartUpdated) {
                total = state.total;
                hasItems = state.items.isNotEmpty;
              }
              
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))
                  ]
                ),
                child: Column(
                  children: [
                    BlocBuilder<CustomerCubit, CustomerState>(
                      builder: (context, customerState) {
                        List<CustomerEntity> customers = [];
                        if (customerState is CustomerLoaded) {
                          customers = customerState.customers;
                        }
                        
                        return Column(
                          children: [
                            DropdownButtonFormField<CustomerEntity>(
                              value: _selectedCustomer,
                              decoration: InputDecoration(
                                labelText: 'العميل (نقدي إذا ترك فارغاً)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                isDense: true,
                              ),
                              items: [
                                const DropdownMenuItem<CustomerEntity>(
                                  value: null,
                                  child: Text('عميل نقدي (بدون حساب)'),
                                ),
                                ...customers.map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c.name),
                                )),
                              ],
                              onChanged: (val) {
                                setState(() {
                                  _selectedCustomer = val;
                                  if (val != null) {
                                    _paidAmountController.text = '0'; // Default to unpaid for credit
                                  } else {
                                    _paidAmountController.clear();
                                  }
                                });
                              },
                            ),
                            if (_selectedCustomer != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 16.0),
                                child: TextField(
                                  controller: _paidAmountController,
                                  decoration: InputDecoration(
                                    labelText: 'المبلغ المدفوع الآن (والباقي آجل)',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    isDense: true,
                                  ),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الإجمالي:', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text('\$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: hasItems ? () => _checkout(total) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('حفظ الفاتورة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    )
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }
}
