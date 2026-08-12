import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/store_controller.dart';
import 'store_dashboard_screen.dart';

class StoreSelectionScreen extends StatefulWidget {
  const StoreSelectionScreen({super.key});

  @override
  State<StoreSelectionScreen> createState() => _StoreSelectionScreenState();
}

class _StoreSelectionScreenState extends State<StoreSelectionScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreController>().fetchStores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Store')),
      body: Consumer<StoreController>(
        builder: (context, controller, _) {
          if (controller.state == StoreState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.state == StoreState.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 50),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage ?? 'Unable to load stores',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      controller.fetchStores();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (controller.stores.isEmpty) {
            return const Center(child: Text('No stores available.'));
          }

          return RefreshIndicator(
            onRefresh: controller.fetchStores,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: controller.stores.length,
              separatorBuilder: (_, __) {
                return const SizedBox(height: 12);
              },
              itemBuilder: (context, index) {
                final store = controller.stores[index];

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      child: Icon(Icons.store_outlined),
                    ),
                    title: Text(
                      store.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(store.address),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoreDashboardScreen(
                            storeId: store.id,
                            storeName: store.name,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
