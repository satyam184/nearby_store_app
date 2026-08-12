import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityController extends ChangeNotifier {
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool isOffline = false;

  ConnectivityController({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity() {
    _initialize();
  }

  Future<void> _initialize() async {
    final result = await _connectivity.checkConnectivity();

    _update(result);

    _subscription = _connectivity.onConnectivityChanged.listen(_update);
  }

  void _update(List<ConnectivityResult> result) {
    final offline = result.contains(ConnectivityResult.none);

    if (offline == isOffline) {
      return;
    }

    isOffline = offline;

    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
