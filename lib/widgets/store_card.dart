import 'package:flutter/material.dart';

import '../data/models/store_model.dart';
import '../screens/customer/product_listing_screen.dart';

class StoreCard extends StatelessWidget {
  final StoreModel store;

  const StoreCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.store)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    store.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (store.distance != null)
                  Text(
                    '${store.distance!.toStringAsFixed(1)} km',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(store.address),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductListingScreen(store: store),
                    ),
                  );
                },
                child: const Text('Browse Products'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
