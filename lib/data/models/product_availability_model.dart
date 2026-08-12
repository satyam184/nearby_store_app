import 'product_model.dart';

class ProductAvailabilityModel {
  final ProductModel product;
  final String storeId;
  final String storeName;
  final String storeAddress;
  final double distance;
  final bool available;
  final bool priority;
  final String recommendationReason;

  const ProductAvailabilityModel({
    required this.product,
    required this.storeId,
    required this.storeName,
    required this.storeAddress,
    required this.distance,
    required this.available,
    required this.priority,
    required this.recommendationReason,
  });

  factory ProductAvailabilityModel.fromJson(Map<String, dynamic> json) {
    final store = json['store'] as Map<String, dynamic>;

    return ProductAvailabilityModel(
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      storeId: store['id'].toString(),
      storeName: store['name'].toString(),
      storeAddress: store['address'].toString(),
      distance: (json['distance'] as num).toDouble(),
      available: json['available'] == true,
      priority: json['priority'] == true,
      recommendationReason: json['recommendationReason']?.toString() ?? '',
    );
  }
}
