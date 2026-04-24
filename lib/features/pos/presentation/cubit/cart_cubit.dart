import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/save_order_usecase.dart';
import '../../../medicines/domain/entities/medicine_entity.dart';
import '../../../medicines/domain/repositories/medicine_repository.dart';
import '../../../customers/domain/entities/customer_entity.dart';
import '../../../customers/domain/entities/transaction_entity.dart';
import '../../../customers/domain/usecases/add_transaction_usecase.dart';
import '../../../customers/domain/usecases/update_customer_usecase.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final SaveOrderUseCase saveOrderUseCase;
  final MedicineRepository medicineRepository; // To deduct stock
  final AddTransactionUseCase addTransactionUseCase;
  final UpdateCustomerUseCase updateCustomerUseCase;
  
  final List<CartItemEntity> _items = [];

  CartCubit({
    required this.saveOrderUseCase,
    required this.medicineRepository,
    required this.addTransactionUseCase,
    required this.updateCustomerUseCase,
  }) : super(CartInitial());

  void addToCart(MedicineEntity medicine) {
    final index = _items.indexWhere((item) => item.medicine.id == medicine.id);
    if (index != -1) {
      if (_items[index].quantity < medicine.quantity) {
        _items[index] = _items[index].copyWith(quantity: _items[index].quantity + 1);
      }
    } else {
      if (medicine.quantity > 0) {
        _items.add(CartItemEntity(medicine: medicine, quantity: 1));
      }
    }
    _emitUpdatedState();
  }

  void removeFromCart(String medicineId) {
    _items.removeWhere((item) => item.medicine.id == medicineId);
    _emitUpdatedState();
  }

  void updateQuantity(String medicineId, int quantity) {
    final index = _items.indexWhere((item) => item.medicine.id == medicineId);
    if (index != -1) {
      if (quantity <= 0) {
        removeFromCart(medicineId);
      } else {
        if (quantity <= _items[index].medicine.quantity) {
           _items[index] = _items[index].copyWith(quantity: quantity);
        } else {
           _items[index] = _items[index].copyWith(quantity: _items[index].medicine.quantity);
        }
        _emitUpdatedState();
      }
    }
  }

  void clearCart() {
    _items.clear();
    _emitUpdatedState();
  }

  double _calculateTotal() {
    return _items.fold(0, (total, item) => total + item.totalPrice);
  }

  void _emitUpdatedState() {
    emit(CartUpdated(items: List.from(_items), total: _calculateTotal()));
  }

  Future<void> checkout({CustomerEntity? customer, double paidAmount = 0.0}) async {
    if (_items.isEmpty) return;

    try {
      final totalAmount = _calculateTotal();
      final orderId = const Uuid().v4();
      final order = OrderEntity(
        id: orderId,
        items: List.from(_items),
        totalAmount: totalAmount,
        date: DateTime.now(),
        customerId: customer?.id,
      );

      // Save order
      await saveOrderUseCase(order);

      // Deduct stock for each item
      for (var item in _items) {
        final updatedMedicine = item.medicine.copyWith(
           quantity: item.medicine.quantity - item.quantity,
        );
        await medicineRepository.addMedicine(updatedMedicine);
      }

      // Handle Customer Transactions
      if (customer != null) {
        final invoiceTransaction = TransactionEntity(
          id: const Uuid().v4(),
          customerId: customer.id,
          amount: totalAmount,
          type: 'invoice',
          date: DateTime.now(),
          description: 'مشتريات فاتورة #$orderId',
        );
        await addTransactionUseCase(invoiceTransaction);

        if (paidAmount > 0) {
          final paymentTransaction = TransactionEntity(
            id: const Uuid().v4(),
            customerId: customer.id,
            amount: paidAmount,
            type: 'payment',
            date: DateTime.now().add(const Duration(seconds: 1)),
            description: 'دفعة نقدية مع الفاتورة',
          );
          await addTransactionUseCase(paymentTransaction);
        }

        final newBalance = customer.balance + totalAmount - paidAmount;
        final updatedCustomer = customer.copyWith(balance: newBalance);
        await updateCustomerUseCase(updatedCustomer);
      }

      clearCart();
      emit(CartCheckoutSuccess());
      emit(const CartUpdated(items: [], total: 0));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }
}
