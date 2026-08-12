import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String nearbyStoresKey = 'nearby_stores_cache';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> saveJson(String key, dynamic data) async {
    await _prefs.setString(key, jsonEncode(data));
  }

  Future<dynamic> getJson(String key) async {
    final value = await _prefs.getString(key);

    if (value == null || value.isEmpty) {
      return null;
    }

    return jsonDecode(value);
  }

  String productsKey(String storeId) {
    return 'products_cache_$storeId';
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Future<void> clear() async {
    await _prefs.clear();
  }
}
