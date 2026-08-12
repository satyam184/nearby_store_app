import '/core/cache/cache_service.dart';
import '/core/network/network_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/location_controller.dart';
import 'controllers/store_controller.dart';
import 'core/network/api_client.dart';
import 'data/api/store_api.dart';
import 'data/services/store_service.dart';
import 'controllers/product_controller.dart';
import 'data/api/product_api.dart';
import 'data/services/product_service.dart';
import 'controllers/cart_controller.dart';
import 'screens/role_selection_screen.dart';
import 'controllers/order_controller.dart';
import 'data/api/order_api.dart';
import 'data/services/order_service.dart';
import 'controllers/connectivity_controller.dart';

void main() {
  final apiClient = ApiClient();

  final storeApi = StoreApi(apiClient);
  final cacheService = CacheService();
  final networkInfo = NetworkInfo();

  final storeService = StoreService(storeApi, cacheService, networkInfo);

  final productApi = ProductApi(apiClient);
  final productService = ProductService(productApi, cacheService, networkInfo);

  final orderApi = OrderApi(apiClient);
  final orderService = OrderService(orderApi);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocationController()),

        ChangeNotifierProvider(create: (_) => StoreController(storeService)),

        ChangeNotifierProvider(
          create: (_) => ProductController(productService),
        ),

        ChangeNotifierProvider(create: (_) => CartController()),

        ChangeNotifierProvider(create: (_) => OrderController(orderService)),
        ChangeNotifierProvider(create: (_) => ConnectivityController()),
      ],
      child: const NearbyStoreApp(),
    ),
  );
}

class NearbyStoreApp extends StatelessWidget {
  const NearbyStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nearby Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const RoleSelectionScreen(),
    );
  }
}
