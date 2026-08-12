import 'package:flutter/material.dart';

import '../data/models/product_availability_model.dart';

class StoreRecommendationCard extends StatelessWidget {
  final ProductAvailabilityModel item;
  final VoidCallback? onTap;

  const StoreRecommendationCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRecommended = item.priority;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: item.available ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isRecommended)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'BEST AVAILABLE STORE',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              if (isRecommended) const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(Icons.store_outlined),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      item.storeName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Text('${item.distance.toStringAsFixed(1)} km'),
                ],
              ),

              const SizedBox(height: 8),

              Text(item.storeAddress),

              const SizedBox(height: 10),

              Row(
                children: [
                  Icon(
                    item.available ? Icons.check_circle : Icons.cancel,
                    size: 18,
                    color: item.available ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      item.available
                          ? '${item.product.stock} in stock'
                          : 'Out of stock',
                      style: TextStyle(
                        color: item.available
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              if (isRecommended) ...[
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onTap,
                    child: const Text('View Product'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
