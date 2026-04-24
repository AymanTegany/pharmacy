import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_orders_usecase.dart';
import 'order_history_state.dart';

class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  final GetOrdersUseCase getOrdersUseCase;

  OrderHistoryCubit({required this.getOrdersUseCase}) : super(OrderHistoryInitial());

  Future<void> loadOrders() async {
    emit(OrderHistoryLoading());
    try {
      final orders = await getOrdersUseCase();
      // Sort orders by date descending (newest first)
      orders.sort((a, b) => b.date.compareTo(a.date));
      emit(OrderHistoryLoaded(orders));
    } catch (e) {
      emit(OrderHistoryError(e.toString()));
    }
  }
}
