import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/product_controller.dart';
import 'product_management_screen.dart';

class StoreDashboardScreen extends StatefulWidget {
  final String storeId;
  final String storeName;

  const StoreDashboardScreen({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<StoreDashboardScreen> createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductController>().fetchStoreProducts(widget.storeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.storeName)),
      body: Consumer<ProductController>(
        builder: (context, controller, _) {
          if (controller.state == ProductState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.state == ProductState.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.errorMessage ?? 'Unable to load products'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: controller.retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final products = controller.products;

          final total = products.length;

          final inStock = products.where((product) => product.stock > 0).length;

          final lowStock = products
              .where((product) => product.stock > 0 && product.stock <= 5)
              .length;

          final outOfStock = products
              .where((product) => product.stock == 0)
              .length;

          return RefreshIndicator(
            onRefresh: controller.retry,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Store Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Products',
                        value: total.toString(),
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'In Stock',
                        value: inStock.toString(),
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Low Stock',
                        value: lowStock.toString(),
                        icon: Icons.warning_amber_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Out of Stock',
                        value: outOfStock.toString(),
                        icon: Icons.remove_shopping_cart_outlined,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductManagementScreen(
                            storeId: widget.storeId,
                            storeName: widget.storeName,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('Manage Products'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}
