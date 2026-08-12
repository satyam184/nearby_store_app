import 'package:flutter/foundation.dart';

import '../data/models/store_model.dart';
import '../data/services/store_service.dart';

enum StoreState { initial, loading, success, empty, error }

class StoreController extends ChangeNotifier {
  bool isOffline = false;
  final StoreService _storeService;

  StoreController(this._storeService);

  StoreState state = StoreState.initial;

  List<StoreModel> stores = [];

  String? errorMessage;

  Future<void> fetchNearbyStores({
    required double latitude,
    required double longitude,
  }) async {
    state = StoreState.loading;
    errorMessage = null;
    isOffline = false;

    notifyListeners();

    try {
      final result = await _storeService.getNearbyStores(
        latitude: latitude,
        longitude: longitude,
      );

      stores = result;

      state = stores.isEmpty ? StoreState.empty : StoreState.success;
    } catch (e) {
      state = StoreState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> fetchStores() async {
    state = StoreState.loading;
    errorMessage = null;

    notifyListeners();

    try {
      final result = await _storeService.getStores();

      stores = result;

      state = stores.isEmpty ? StoreState.empty : StoreState.success;
    } catch (e) {
      state = StoreState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }
}
