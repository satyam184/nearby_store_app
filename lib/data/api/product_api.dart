import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/product_model.dart';
import '../models/product_availability_model.dart';

class ProductApi {
  final ApiClient _apiClient;

  ProductApi(this._apiClient);

  Future<List<ProductModel>> getStoreProducts(String storeId) async {
    final response = await _apiClient.get(
      '${ApiConstants.products}/store/$storeId',
    );

    final data = response['data'] as List;

    return data
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> getProductById(String productId) async {
    final response = await _apiClient.get(
      '${ApiConstants.products}/$productId',
    );

    return ProductModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await _apiClient.get(
      '${ApiConstants.products}/search',
      queryParameters: {'q': query},
    );

    final data = response['data'] as List;

    return data
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductAvailabilityModel>> searchNearbyProducts({
    required String query,
    required double latitude,
    required double longitude,
  }) async {
    final response = await _apiClient.get(
      '${ApiConstants.products}/search/nearby',
      queryParameters: {
        'query': query,
        'lat': latitude.toString(),
        'lng': longitude.toString(),
      },
    );

    final data = response['data'] as List;

    return data
        .map(
          (json) =>
              ProductAvailabilityModel.fromJson(json as Map<String, dynamic>),
        )
        .toList();
  }

  Future<ProductModel> createProduct({
    required String storeId,
    required String name,
    required String description,
    required double price,
    required String image,
    required String category,
    required int stock,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.products,
      body: {
        'storeId': storeId,
        'name': name,
        'description': description,
        'price': price,
        'image': image,
        'category': category,
        'stock': stock,
      },
    );

    return ProductModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<ProductModel> updateProduct({
    required String productId,
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiClient.put(
      '${ApiConstants.products}/$productId',
      body: data,
    );

    return ProductModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String productId) async {
    await _apiClient.delete('${ApiConstants.products}/$productId');
  }

  Future<ProductModel> updateStock({
    required String productId,
    required int stock,
  }) async {
    final response = await _apiClient.patch(
      '${ApiConstants.products}/$productId/stock',
      body: {'stock': stock},
    );

    return ProductModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
