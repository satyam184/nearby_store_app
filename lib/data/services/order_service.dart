import '../api/order_api.dart';
import '../models/order_model.dart';

class OrderService {
  final OrderApi _orderApi;

  OrderService(this._orderApi);

  Future<OrderModel> createOrder({
    required String storeId,
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? customer,
  }) {
    return _orderApi.createOrder(
      storeId: storeId,
      items: items,
      customer: customer,
    );
  }

  Future<OrderModel> getOrder(String orderId) {
    return _orderApi.getOrder(orderId);
  }
}
