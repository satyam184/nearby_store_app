import '/controllers/connectivity_controller.dart';
import '/widgets/offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/location_controller.dart';
import '../../controllers/store_controller.dart';
import '../../widgets/store_card.dart';

class NearbyStoresScreen extends StatefulWidget {
  const NearbyStoresScreen({super.key});

  @override
  State<NearbyStoresScreen> createState() => _NearbyStoresScreenState();
}

class _NearbyStoresScreenState extends State<NearbyStoresScreen> {
  static const double demoLatitude = 28.6139;
  static const double demoLongitude = 77.2090;
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLocationChoice();
    });
  }

  void _showLocationChoice() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, size: 48),

                const SizedBox(height: 16),

                const Text(
                  'Choose Location',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Use your current location or try the demo location.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _loadStores();
                    },
                    icon: const Icon(Icons.my_location),
                    label: const Text('Use Current Location'),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _loadDemoStores();
                    },
                    icon: const Icon(Icons.location_city),
                    label: const Text('Use Demo Location — New Delhi'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadDemoStores() async {
    final storeController = context.read<StoreController>();

    await storeController.fetchNearbyStores(
      latitude: demoLatitude,
      longitude: demoLongitude,
    );
  }

  Future<void> _loadStores() async {
    final locationController = context.read<LocationController>();

    final storeController = context.read<StoreController>();

    await locationController.getCurrentLocation();

    if (!mounted) return;

    final locationState = locationController.state;

    if (locationState != LocationState.success) {
      return;
    }

    final position = locationController.position;

    if (position == null) {
      return;
    }

    await storeController.fetchNearbyStores(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Stores')),
      body: Column(
        children: [
          Consumer<ConnectivityController>(
            builder: (context, connectivity, _) {
              if (!connectivity.isOffline) {
                return const SizedBox.shrink();
              }

              return const OfflineBanner();
            },
          ),

          Expanded(
            child: Consumer2<LocationController, StoreController>(
              builder: (context, locationController, storeController, _) {
                if (locationController.state == LocationState.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (locationController.state == LocationState.serviceDisabled) {
                  return _LocationErrorView(
                    icon: Icons.location_off,
                    title: 'Location is disabled',
                    message:
                        'Please enable location services to find nearby stores.',
                    buttonText: 'Open Location Settings',
                    onPressed: () async {
                      await locationController.openLocationSettings();

                      if (mounted) {
                        _loadStores();
                      }
                    },
                  );
                }

                if (locationController.state ==
                    LocationState.permissionDenied) {
                  return _LocationErrorView(
                    icon: Icons.location_disabled,
                    title: 'Location permission required',
                    message: 'Allow location access to find stores near you.',
                    buttonText: 'Allow Location',
                    onPressed: _loadStores,
                  );
                }

                if (locationController.state ==
                    LocationState.permissionDeniedForever) {
                  return _LocationErrorView(
                    icon: Icons.settings,
                    title: 'Location permission blocked',
                    message: 'Please enable location permission from Settings.',
                    buttonText: 'Open Settings',
                    onPressed: () async {
                      await locationController.openAppSettings();
                    },
                  );
                }

                if (locationController.state == LocationState.error) {
                  return _LocationErrorView(
                    icon: Icons.error_outline,
                    title: 'Unable to get location',
                    message:
                        locationController.errorMessage ?? 'Please try again.',
                    buttonText: 'Retry',
                    onPressed: _loadStores,
                  );
                }

                if (storeController.state == StoreState.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (storeController.state == StoreState.error) {
                  return _LocationErrorView(
                    icon: Icons.cloud_off,
                    title: 'Unable to load stores',
                    message:
                        storeController.errorMessage ?? 'Please try again.',
                    buttonText: 'Retry',
                    onPressed: _loadStores,
                  );
                }

                if (storeController.state == StoreState.empty) {
                  return const Center(child: Text('No stores found nearby.'));
                }

                return RefreshIndicator(
                  onRefresh: _loadStores,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: storeController.stores.length,
                    itemBuilder: (context, index) {
                      final store = storeController.stores[index];

                      return StoreCard(store: store);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationErrorView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onPressed;

  const _LocationErrorView({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(buttonText)),
          ],
        ),
      ),
    );
  }
}
