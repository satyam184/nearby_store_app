import 'dart:convert';

import 'package:assignment/core/constants/api_constants.dart';
import 'package:http/http.dart' as _apiClient;

import '../../core/cache/cache_service.dart';
import '../../core/network/network_info.dart';
import '../api/store_api.dart';
import '../models/store_model.dart';

class StoreService {
  final StoreApi _storeApi;
  final CacheService _cacheService;
  final NetworkInfo _networkInfo;

  StoreService(this._storeApi, this._cacheService, this._networkInfo);

  Future<List<StoreModel>> getNearbyStores({
    required double latitude,
    required double longitude,
  }) async {
    Object? apiError;

    try {
      final connected = await _networkInfo.isConnected;

      if (connected) {
        final stores = await _storeApi.getNearbyStores(
          latitude: latitude,
          longitude: longitude,
        );

        await _cacheService.saveJson(
          CacheService.nearbyStoresKey,
          stores
              .map(
                (store) => {
                  'id': store.id,
                  'name': store.name,
                  'address': store.address,
                  'latitude': store.latitude,
                  'longitude': store.longitude,
                  'phone': store.phone,
                  'isActive': store.isActive,
                  'distance': store.distance,
                },
              )
              .toList(),
        );

        return stores;
      }
    } catch (e) {
      apiError = e;
    }

    final cached = await _cacheService.getJson(CacheService.nearbyStoresKey);

    if (cached is List && cached.isNotEmpty) {
      return cached
          .map((json) => StoreModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }

    if (apiError != null) {
      throw apiError;
    }

    return [];
  }

  Future<List<StoreModel>> getStores() async {
    final response = await _apiClient.get(Uri.parse(ApiConstants.stores));

    if (response.statusCode != 200) {
      throw Exception('Failed to load stores');
    }

    final data = jsonDecode(response.body)['data'] as List;

    return data
        .map((json) => StoreModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
