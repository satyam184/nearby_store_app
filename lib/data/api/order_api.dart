import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/order_model.dart';

class OrderApi {
  final ApiClient _apiClient;

  OrderApi(this._apiClient);

  Future<OrderModel> createOrder({
    required String storeId,
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? customer,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.orders,
      body: {'storeId': storeId, 'items': items, 'customer': customer ?? {}},
    );

    return OrderModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<OrderModel> getOrder(String orderId) async {
    final response = await _apiClient.get('${ApiConstants.orders}/$orderId');

    return OrderModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
