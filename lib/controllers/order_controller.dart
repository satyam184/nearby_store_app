import 'package:flutter/foundation.dart';

import '../data/models/order_model.dart';
import '../data/services/order_service.dart';

enum OrderState { initial, loading, success, error }

class OrderController extends ChangeNotifier {
  final OrderService _orderService;

  OrderController(this._orderService);

  OrderState state = OrderState.initial;

  OrderModel? order;

  String? errorMessage;

  Future<bool> placeOrder({
    required String storeId,
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? customer,
  }) async {
    state = OrderState.loading;
    errorMessage = null;

    notifyListeners();

    try {
      order = await _orderService.createOrder(
        storeId: storeId,
        items: items,
        customer: customer,
      );

      state = OrderState.success;

      notifyListeners();

      return true;
    } catch (e) {
      state = OrderState.error;
      errorMessage = e.toString();

      notifyListeners();

      return false;
    }
  }
}
