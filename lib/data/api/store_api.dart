import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/store_model.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StoreApi {
  final ApiClient _apiClient;

  StoreApi(this._apiClient);

  Future<List<StoreModel>> getNearbyStores({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _apiClient.get(
      '${ApiConstants.stores}/nearby',
      queryParameters: {
        'lat': latitude.toString(),
        'lng': longitude.toString(),
      },
    );

    final data = response['data'] as List;

    return data
        .map((json) => StoreModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
