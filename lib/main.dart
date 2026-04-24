import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/medicines/data/models/medicine_model.dart';
import 'features/medicines/data/datasources/medicine_local_datasource.dart';
import 'features/medicines/data/repositories/medicine_repository_impl.dart';
import 'features/medicines/domain/usecases/get_medicines_usecase.dart';
import 'features/medicines/domain/usecases/add_medicine_usecase.dart';
import 'features/medicines/domain/usecases/update_medicine_usecase.dart';
import 'features/medicines/domain/usecases/delete_medicine_usecase.dart';
import 'features/medicines/presentation/cubit/medicine_cubit.dart';

import 'features/customers/data/models/customer_model.dart';
import 'features/customers/data/models/transaction_model.dart';
import 'features/customers/data/datasources/customer_local_datasource.dart';
import 'features/customers/data/datasources/transaction_local_datasource.dart';
import 'features/customers/data/repositories/customer_repository_impl.dart';
import 'features/customers/data/repositories/transaction_repository_impl.dart';
import 'features/customers/domain/usecases/get_customers_usecase.dart';
import 'features/customers/domain/usecases/add_customer_usecase.dart';
import 'features/customers/domain/usecases/update_customer_usecase.dart';
import 'features/customers/domain/usecases/get_transactions_usecase.dart';
import 'features/customers/domain/usecases/add_transaction_usecase.dart';
import 'features/customers/presentation/cubit/customer_cubit.dart';
import 'features/customers/presentation/cubit/customer_statement_cubit.dart';

import 'features/pos/data/models/cart_item_model.dart';
import 'features/pos/data/models/order_model.dart';
import 'features/pos/data/datasources/order_local_datasource.dart';
import 'features/pos/data/repositories/order_repository_impl.dart';
import 'features/pos/domain/usecases/save_order_usecase.dart';
import 'features/pos/domain/usecases/get_orders_usecase.dart';
import 'features/pos/presentation/cubit/cart_cubit.dart';
import 'features/pos/presentation/cubit/order_history_cubit.dart';

import 'features/pos/presentation/pages/pos_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive and register adapters
  await Hive.initFlutter();
  Hive.registerAdapter(MedicineModelAdapter()); // TypeId: 0
  Hive.registerAdapter(CartItemModelAdapter()); // TypeId: 1
  Hive.registerAdapter(OrderModelAdapter()); // TypeId: 2
  Hive.registerAdapter(CustomerModelAdapter()); // TypeId: 3
  Hive.registerAdapter(TransactionModelAdapter()); // TypeId: 4
  
  // Open Hive boxes
  final medicineBox = await Hive.openBox<MedicineModel>('medicines');
  final orderBox = await Hive.openBox<OrderModel>('orders');
  final customerBox = await Hive.openBox<CustomerModel>('customers');
  final transactionBox = await Hive.openBox<TransactionModel>('transactions');
  
  // Setup Dependency Injection (Medicines)
  final medicineLocalDataSource = MedicineLocalDataSourceImpl(medicineBox);
  final medicineRepository = MedicineRepositoryImpl(medicineLocalDataSource);
  final getMedicinesUseCase = GetMedicinesUseCase(medicineRepository);
  final addMedicineUseCase = AddMedicineUseCase(medicineRepository);
  final updateMedicineUseCase = UpdateMedicineUseCase(medicineRepository);
  final deleteMedicineUseCase = DeleteMedicineUseCase(medicineRepository);

  // Setup Dependency Injection (Customers)
  final customerLocalDataSource = CustomerLocalDataSourceImpl(customerBox);
  final customerRepository = CustomerRepositoryImpl(customerLocalDataSource);
  final getCustomersUseCase = GetCustomersUseCase(customerRepository);
  final addCustomerUseCase = AddCustomerUseCase(customerRepository);
  final updateCustomerUseCase = UpdateCustomerUseCase(customerRepository);

  // Setup Dependency Injection (Transactions)
  final transactionLocalDataSource = TransactionLocalDataSourceImpl(transactionBox);
  final transactionRepository = TransactionRepositoryImpl(transactionLocalDataSource);
  final getTransactionsUseCase = GetTransactionsUseCase(transactionRepository);
  final addTransactionUseCase = AddTransactionUseCase(transactionRepository);

  // Setup Dependency Injection (POS)
  final orderLocalDataSource = OrderLocalDataSourceImpl(orderBox);
  final orderRepository = OrderRepositoryImpl(orderLocalDataSource);
  final saveOrderUseCase = SaveOrderUseCase(orderRepository);
  final getOrdersUseCase = GetOrdersUseCase(orderRepository);
  
  runApp(MyApp(
    getMedicinesUseCase: getMedicinesUseCase,
    addMedicineUseCase: addMedicineUseCase,
    updateMedicineUseCase: updateMedicineUseCase,
    deleteMedicineUseCase: deleteMedicineUseCase,
    
    getCustomersUseCase: getCustomersUseCase,
    addCustomerUseCase: addCustomerUseCase,
    updateCustomerUseCase: updateCustomerUseCase,
    
    getTransactionsUseCase: getTransactionsUseCase,
    addTransactionUseCase: addTransactionUseCase,

    saveOrderUseCase: saveOrderUseCase,
    getOrdersUseCase: getOrdersUseCase,
    medicineRepository: medicineRepository,
  ));
}

class MyApp extends StatelessWidget {
  // Medicines
  final GetMedicinesUseCase getMedicinesUseCase;
  final AddMedicineUseCase addMedicineUseCase;
  final UpdateMedicineUseCase updateMedicineUseCase;
  final DeleteMedicineUseCase deleteMedicineUseCase;
  final MedicineRepositoryImpl medicineRepository;
  
  // Customers
  final GetCustomersUseCase getCustomersUseCase;
  final AddCustomerUseCase addCustomerUseCase;
  final UpdateCustomerUseCase updateCustomerUseCase;
  
  // Transactions
  final GetTransactionsUseCase getTransactionsUseCase;
  final AddTransactionUseCase addTransactionUseCase;

  // POS
  final SaveOrderUseCase saveOrderUseCase;
  final GetOrdersUseCase getOrdersUseCase;

  const MyApp({
    super.key,
    required this.getMedicinesUseCase,
    required this.addMedicineUseCase,
    required this.updateMedicineUseCase,
    required this.deleteMedicineUseCase,
    required this.medicineRepository,

    required this.getCustomersUseCase,
    required this.addCustomerUseCase,
    required this.updateCustomerUseCase,

    required this.getTransactionsUseCase,
    required this.addTransactionUseCase,

    required this.saveOrderUseCase,
    required this.getOrdersUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => MedicineCubit(
            getMedicinesUseCase: getMedicinesUseCase,
            addMedicineUseCase: addMedicineUseCase,
            updateMedicineUseCase: updateMedicineUseCase,
            deleteMedicineUseCase: deleteMedicineUseCase,
          ),
        ),
        BlocProvider(
          create: (context) => CustomerCubit(
            getCustomersUseCase: getCustomersUseCase,
            addCustomerUseCase: addCustomerUseCase,
            updateCustomerUseCase: updateCustomerUseCase,
          ),
        ),
        BlocProvider(
          create: (context) => CustomerStatementCubit(
            getTransactionsUseCase: getTransactionsUseCase,
            addTransactionUseCase: addTransactionUseCase,
            updateCustomerUseCase: updateCustomerUseCase,
          ),
        ),
        BlocProvider(
          create: (context) => CartCubit(
            saveOrderUseCase: saveOrderUseCase,
            medicineRepository: medicineRepository,
            addTransactionUseCase: addTransactionUseCase,
            updateCustomerUseCase: updateCustomerUseCase,
          ),
        ),
        BlocProvider(
          create: (context) => OrderHistoryCubit(
            getOrdersUseCase: getOrdersUseCase,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'نظام إدارة الصيدلية',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar', 'EG'),
        ],
        locale: const Locale('ar', 'EG'),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
          fontFamily: 'Cairo', // Fallback to system font if Cairo isn't there, but it looks good
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            elevation: 4,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        home: const PosPage(), // The main page is now the POS Cashier screen
      ),
    );
  }
}
