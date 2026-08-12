import 'package:flutter/foundation.dart';

import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';

class CartController extends ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  List<CartItemModel> get items => _items.values.toList();

  String? storeId;

  int get itemCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _items.values.fold(0, (sum, item) => sum + item.total);
  }

  double get deliveryFee {
    if (_items.isEmpty) return 0;

    return subtotal >= 499 ? 0 : 30;
  }

  double get total => subtotal + deliveryFee;

  bool contains(String productId) {
    return _items.containsKey(productId);
  }

  int quantityFor(String productId) {
    return _items[productId]?.quantity ?? 0;
  }

  void addProduct(ProductModel product, {required String productStoreId}) {
    if (product.stock <= 0) return;

    if (storeId != null && storeId != productStoreId) {
      return;
    }

    storeId ??= productStoreId;

    final existing = _items[product.id];

    if (existing == null) {
      _items[product.id] = CartItemModel(product: product, quantity: 1);
    } else {
      if (existing.quantity >= product.stock) {
        return;
      }

      existing.quantity++;
    }

    notifyListeners();
  }

  void increaseQuantity(String productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity >= item.product.stock) {
      return;
    }

    item.quantity++;

    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      item.quantity--;
    }

    notifyListeners();
  }

  void removeProduct(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    storeId = null;
    notifyListeners();
  }
}
