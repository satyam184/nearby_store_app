import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/product_model.dart';
import '../data/services/product_service.dart';

enum ProductState { initial, loading, success, empty, error }

class ProductController extends ChangeNotifier {
  final ProductService _productService;

  ProductController(this._productService);

  ProductState state = ProductState.initial;

  List<ProductModel> products = [];

  String? errorMessage;

  String? selectedStoreId;

  Timer? _searchDebounce;

  Future<void> fetchStoreProducts(String storeId) async {
    selectedStoreId = storeId;

    state = ProductState.loading;
    errorMessage = null;

    notifyListeners();

    try {
      final result = await _productService.getStoreProducts(storeId);

      products = result;

      state = products.isEmpty ? ProductState.empty : ProductState.success;
    } catch (e) {
      state = ProductState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  void search(String query) {
    _searchDebounce?.cancel();

    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      if (selectedStoreId != null) {
        fetchStoreProducts(selectedStoreId!);
      }

      return;
    }

    _searchDebounce = Timer(
      const Duration(milliseconds: 400),
      () => _performSearch(trimmedQuery),
    );
  }

  Future<void> _performSearch(String query) async {
    state = ProductState.loading;
    errorMessage = null;

    notifyListeners();

    try {
      final result = await _productService.searchProducts(query);

      // Search API searches all stores.
      // The product listing must only show products
      // belonging to the currently selected store.
      if (selectedStoreId != null) {
        products = result
            .where((product) => product.storeId == selectedStoreId)
            .toList();
      } else {
        products = result;
      }

      state = products.isEmpty ? ProductState.empty : ProductState.success;
    } catch (e) {
      state = ProductState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> retry() async {
    if (selectedStoreId == null) return;

    await fetchStoreProducts(selectedStoreId!);
  }

  Future<void> addProduct({
    required String storeId,
    required String name,
    required String description,
    required double price,
    required String image,
    required String category,
    required int stock,
  }) async {
    try {
      await _productService.createProduct(
        storeId: storeId,
        name: name,
        description: description,
        price: price,
        image: image,
        category: category,
        stock: stock,
      );

      await fetchStoreProducts(storeId);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> editProduct({
    required String productId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _productService.updateProduct(productId: productId, data: data);

      if (selectedStoreId != null) {
        await fetchStoreProducts(selectedStoreId!);
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeProduct(String productId) async {
    try {
      await _productService.deleteProduct(productId);

      if (selectedStoreId != null) {
        await fetchStoreProducts(selectedStoreId!);
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> changeStock({
    required String productId,
    required int stock,
  }) async {
    try {
      await _productService.updateStock(productId: productId, stock: stock);

      if (selectedStoreId != null) {
        await fetchStoreProducts(selectedStoreId!);
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
