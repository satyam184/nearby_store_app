import '/core/cache/cache_service.dart';
import '/core/network/network_info.dart';

import '../api/product_api.dart';
import '../models/product_model.dart';
import '../models/product_availability_model.dart';

class ProductService {
  final ProductApi _productApi;

  final CacheService _cacheService;
  final NetworkInfo _networkInfo;

  ProductService(this._productApi, this._cacheService, this._networkInfo);

  Future<List<ProductModel>> getStoreProducts(String storeId) async {
    Object? apiError;

    try {
      final connected = await _networkInfo.isConnected;

      if (connected) {
        final products = await _productApi.getStoreProducts(storeId);

        await _cacheService.saveJson(
          _cacheService.productsKey(storeId),
          products.map((product) {
            return {
              'id': product.id,
              'storeId': product.storeId,
              'name': product.name,
              'description': product.description,
              'price': product.price,
              'image': product.image,
              'category': product.category,
              'stock': product.stock,
              'isActive': product.isActive,
            };
          }).toList(),
        );

        return products;
      }
    } catch (e) {
      apiError = e;
    }

    final cached = await _cacheService.getJson(
      _cacheService.productsKey(storeId),
    );

    if (cached is List && cached.isNotEmpty) {
      return cached
          .map((json) => ProductModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }

    if (apiError != null) {
      throw apiError;
    }

    return [];
  }

  Future<ProductModel> getProductById(String productId) {
    return _productApi.getProductById(productId);
  }

  Future<List<ProductModel>> searchProducts(String query) {
    return _productApi.searchProducts(query);
  }

  Future<List<ProductAvailabilityModel>> searchNearbyProducts({
    required String query,
    required double latitude,
    required double longitude,
  }) {
    return _productApi.searchNearbyProducts(
      query: query,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<ProductModel> createProduct({
    required String storeId,
    required String name,
    required String description,
    required double price,
    required String image,
    required String category,
    required int stock,
  }) {
    return _productApi.createProduct(
      storeId: storeId,
      name: name,
      description: description,
      price: price,
      image: image,
      category: category,
      stock: stock,
    );
  }

  Future<ProductModel> updateProduct({
    required String productId,
    required Map<String, dynamic> data,
  }) {
    return _productApi.updateProduct(productId: productId, data: data);
  }

  Future<void> deleteProduct(String productId) {
    return _productApi.deleteProduct(productId);
  }

  Future<ProductModel> updateStock({
    required String productId,
    required int stock,
  }) {
    return _productApi.updateStock(productId: productId, stock: stock);
  }
}
