import '/controllers/cart_controller.dart';
import '/screens/customer/cart_screen.dart';
import '/screens/customer/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/product_controller.dart';
import '../../data/models/store_model.dart';
import '../../widgets/product_card.dart';

class ProductListingScreen extends StatefulWidget {
  final StoreModel store;

  const ProductListingScreen({super.key, required this.store});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductController>().fetchStoreProducts(widget.store.id);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.store.name),
        actions: [
          Consumer<CartController>(
            builder: (context, cart, _) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: Badge(
                  isLabelVisible: cart.itemCount > 0,
                  label: Text('${cart.itemCount}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: context.read<ProductController>().search,
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();

                          context.read<ProductController>().search('');

                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          Expanded(
            child: Consumer<ProductController>(
              builder: (context, controller, _) {
                switch (controller.state) {
                  case ProductState.initial:
                  case ProductState.loading:
                    return const Center(child: CircularProgressIndicator());

                  case ProductState.empty:
                    return const Center(child: Text('No products found.'));

                  case ProductState.error:
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 50),
                            const SizedBox(height: 12),
                            Text(
                              controller.errorMessage ??
                                  'Unable to load products',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: controller.retry,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );

                  case ProductState.success:
                    return RefreshIndicator(
                      onRefresh: controller.retry,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.products.length,
                        itemBuilder: (context, index) {
                          final product = controller.products[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ProductCard(
                              product: product,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailScreen(product: product),
                                  ),
                                );
                              },
                              onAdd: () {
                                context.read<CartController>().addProduct(
                                  product,
                                  productStoreId: product.storeId,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name} added to cart',
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
